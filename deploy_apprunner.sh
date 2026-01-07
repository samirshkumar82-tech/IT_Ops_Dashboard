#!/bin/bash

# AWS App Runner deployment script for IT Operations Dashboard

# Prerequisites:
# - AWS CLI installed and configured
# - AWS App Runner and ECR permissions
# - Docker installed

# Set variables
SERVICE_NAME="it-ops-dashboard"
REPO_NAME="it-ops-dashboard-repo"
AWS_REGION="us-east-1"  # Change to your preferred region

echo "Starting AWS App Runner deployment..."

# Create ECR repository
aws ecr create-repository --repository-name $REPO_NAME --region $AWS_REGION

# Get login token for ECR
aws ecr get-login-password --region $AWS_REGION | docker login --username AWS --password-stdin $(aws sts get-caller-identity --query AccountId --output text).dkr.ecr.$AWS_REGION.amazonaws.com

# Build and tag Docker image
docker build -t $REPO_NAME .
docker tag $REPO_NAME:latest $(aws sts get-caller-identity --query AccountId --output text).dkr.ecr.$AWS_REGION.amazonaws.com/$REPO_NAME:latest

# Push image to ECR
docker push $(aws sts get-caller-identity --query AccountId --output text).dkr.ecr.$AWS_REGION.amazonaws.com/$REPO_NAME:latest

# Create App Runner service
cat > apprunner-config.yaml << EOF
ServiceName: $SERVICE_NAME
SourceConfiguration:
  ImageRepository:
    ImageIdentifier: $(aws sts get-caller-identity --query AccountId --output text).dkr.ecr.$AWS_REGION.amazonaws.com/$REPO_NAME:latest
    ImageConfiguration:
      Port: '8080'
      RuntimeEnvironmentVariables:
        - Name: ENV
          Value: production
    ImageRepositoryType: ECR
HealthCheckConfiguration:
  Protocol: HTTP
  Path: /
EOF

# Deploy the service
aws apprunner create-service --service-name $SERVICE_NAME --cli-input-yaml file://apprunner-config.yaml

echo "Deployment initiated! You can check the status in the AWS Console under App Runner services."

# Clean up temporary file
rm apprunner-config.yaml