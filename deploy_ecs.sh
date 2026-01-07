#!/bin/bash

# AWS ECS Deployment Script for IT Operations Dashboard
# This script builds and deploys the application to AWS ECS using ECR

set -e  # Exit on any error

# Configuration variables - you should set these before running the script
ECR_REPOSITORY="${ECR_REPOSITORY:-it-ops-dashboard}"
AWS_REGION="${AWS_REGION:-us-east-1}"
ECS_CLUSTER="${ECS_CLUSTER:-it-ops-cluster}"
ECS_SERVICE="${ECS_SERVICE:-it-ops-service}"
TASK_DEFINITION_NAME="${TASK_DEFINITION_NAME:-it-ops-dashboard-task}"

echo "Starting deployment to AWS ECS..."

# Check if AWS CLI is installed
if ! command -v aws &> /dev/null; then
    echo "AWS CLI is not installed. Please install it first."
    exit 1
fi

# Check if Docker is installed
if ! command -v docker &> /dev/null; then
    echo "Docker is not installed. Please install it first."
    exit 1
fi

# Login to ECR
echo "Logging in to ECR..."
aws ecr get-login-password --region $AWS_REGION | docker login --username AWS --password-stdin $(aws sts get-caller-identity --query AccountId --output text).dkr.ecr.$AWS_REGION.amazonaws.com

# Create ECR repository if it doesn't exist
echo "Creating ECR repository..."
aws ecr describe-repositories --repository-names $ECR_REPOSITORY --region $AWS_REGION > /dev/null 2>&1 || \
    aws ecr create-repository --repository-name $ECR_REPOSITORY --region $AWS_REGION --image-scanning-configuration scanOnPush=true

# Build the Docker image
echo "Building Docker image..."
docker build -t $ECR_REPOSITORY .

# Tag the image for ECR
ECR_URL=$(aws sts get-caller-identity --query AccountId --output text).dkr.ecr.$AWS_REGION.amazonaws.com/$ECR_REPOSITORY
docker tag $ECR_REPOSITORY:latest $ECR_URL:latest

# Push the image to ECR
echo "Pushing image to ECR..."
docker push $ECR_URL:latest

# Create or update the task definition
echo "Creating/updating task definition..."
TASK_DEFINITION=$(cat <<EOF
{
    "family": "$TASK_DEFINITION_NAME",
    "networkMode": "awsvpc",
    "requiresCompatibilities": ["FARGATE"],
    "cpu": "256",
    "memory": "512",
    "executionRoleArn": "arn:aws:iam::$(aws sts get-caller-identity --query AccountId --output text):role/ecsTaskExecutionRole",
    "taskRoleArn": "arn:aws:iam::$(aws sts get-caller-identity --query AccountId --output text):role/ecsTaskExecutionRole",
    "runtimePlatform": {
        "cpuArchitecture": "X86_64",
        "operatingSystemFamily": "LINUX"
    },
    "containerDefinitions": [
        {
            "name": "it-ops-dashboard",
            "image": "$ECR_URL:latest",
            "portMappings": [
                {
                    "containerPort": 8080,
                    "protocol": "tcp"
                }
            ],
            "environment": [
                {
                    "name": "ENVIRONMENT",
                    "value": "production"
                },
                {
                    "name": "SECRET_KEY",
                    "value": "$(openssl rand -base64 32)"
                }
            ],
            "logConfiguration": {
                "logDriver": "awslogs",
                "options": {
                    "awslogs-group": "/ecs/$TASK_DEFINITION_NAME",
                    "awslogs-region": "$AWS_REGION",
                    "awslogs-stream-prefix": "ecs"
                }
            },
            "essential": true
        }
    ]
}
EOF
)

# Create CloudWatch log group
aws logs create-log-group --log-group-name "/ecs/$TASK_DEFINITION_NAME" --region $AWS_REGION > /dev/null 2>&1 || true

# Register the task definition
echo "Registering task definition..."
aws ecs register-task-definition --region $AWS_REGION --cli-input-json "$TASK_DEFINITION" > /dev/null

# Create ECS cluster if it doesn't exist
echo "Creating ECS cluster if it doesn't exist..."
aws ecs create-cluster --cluster-name $ECS_CLUSTER --region $AWS_REGION > /dev/null 2>&1 || true

# Create or update the service
echo "Creating/updating ECS service..."
SERVICE_DEFINITION=$(cat <<EOF
{
    "cluster": "$ECS_CLUSTER",
    "service": "$ECS_SERVICE",
    "taskDefinition": "$TASK_DEFINITION_NAME",
    "desiredCount": 1,
    "launchType": "FARGATE",
    "networkConfiguration": {
        "awsvpcConfiguration": {
            "subnets": [$(aws ec2 describe-subnets --filters "Name=default-for-az,Values=true" --query 'Subnets[0:2][].SubnetId' --output text --region $AWS_REGION | sed 's/\t/","/g' | sed 's/^/"/' | sed 's/$/"/')],
            "securityGroups": [$(aws ec2 describe-security-groups --filters "Name=group-name,Values=default" --query 'SecurityGroups[0].GroupId' --output text --region $AWS_REGION | sed 's/^/"/' | sed 's/$/"/')],
            "assignPublicIp": "ENABLED"
        }
    }
}
EOF
)

# Check if service exists and update it, otherwise create new service
if aws ecs describe-services --cluster $ECS_CLUSTER --services $ECS_SERVICE --region $AWS_REGION --query 'services[0].status' --output text 2>/dev/null | grep -q "ACTIVE"; then
    echo "Updating existing ECS service..."
    aws ecs update-service --cluster $ECS_CLUSTER --service $ECS_SERVICE --task-definition $TASK_DEFINITION_NAME --desired-count 1 --region $AWS_REGION > /dev/null
else
    echo "Creating new ECS service..."
    aws ecs create-service --region $AWS_REGION --cli-input-json "$SERVICE_DEFINITION" > /dev/null
fi

echo "Deployment completed successfully!"
echo "Your IT Operations Dashboard is now running on ECS."
echo "You can access it using the public IP of your ECS task."