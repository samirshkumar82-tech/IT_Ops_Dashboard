@echo off
REM AWS ECS Deployment Script for IT Operations Dashboard (Windows Batch)
REM This script builds and deploys the application to AWS ECS using ECR

echo Starting deployment to AWS ECS...

REM Check if AWS CLI is installed
where aws >nul 2>nul
if %errorlevel% neq 0 (
    echo AWS CLI is not installed. Please install it first.
    echo Visit: https://aws.amazon.com/cli/
    exit /b 1
)

REM Check if Docker is installed
where docker >nul 2>nul
if %errorlevel% neq 0 (
    echo Docker is not installed. Please install it first.
    echo Visit: https://docs.docker.com/get-docker/
    exit /b 1
)

REM Configuration variables - you should set these before running the script
set ECR_REPOSITORY=%ECR_REPOSITORY%
if "%ECR_REPOSITORY%"=="" set ECR_REPOSITORY=it-ops-dashboard

set AWS_REGION=%AWS_REGION%
if "%AWS_REGION%"=="" set AWS_REGION=us-east-1

set ECS_CLUSTER=%ECS_CLUSTER%
if "%ECS_CLUSTER%"=="" set ECS_CLUSTER=it-ops-cluster

set ECS_SERVICE=%ECS_SERVICE%
if "%ECS_SERVICE%"=="" set ECS_SERVICE=it-ops-service

set TASK_DEFINITION_NAME=%TASK_DEFINITION_NAME%
if "%TASK_DEFINITION_NAME%"=="" set TASK_DEFINITION_NAME=it-ops-dashboard-task

echo Configuration:
echo   ECR Repository: %ECR_REPOSITORY%
echo   AWS Region: %AWS_REGION%
echo   ECS Cluster: %ECS_CLUSTER%
echo   ECS Service: %ECS_SERVICE%
echo   Task Definition: %TASK_DEFINITION_NAME%
echo.

REM Get AWS Account ID
for /f %%i in ('aws sts get-caller-identity --query AccountId --output text') do set AWS_ACCOUNT_ID=%%i
set ECR_URL=%AWS_ACCOUNT_ID%.dkr.ecr.%AWS_REGION%.amazonaws.com/%ECR_REPOSITORY%

echo Logging in to ECR...
aws ecr get-login-password --region %AWS_REGION% | docker login --username AWS --password-stdin %ECR_URL:.dkr.ecr.*=%%ECR_URL:*dkr.ecr.=%

REM Alternative login method for Windows
aws ecr get-login-password --region %AWS_REGION% | docker login --username AWS --password-stdin %AWS_ACCOUNT_ID%.dkr.ecr.%AWS_REGION%.amazonaws.com

REM Create ECR repository if it doesn't exist
echo Creating ECR repository...
aws ecr describe-repositories --repository-names %ECR_REPOSITORY% --region %AWS_REGION% >nul 2>&1
if %errorlevel% neq 0 (
    aws ecr create-repository --repository-name %ECR_REPOSITORY% --region %AWS_REGION% --image-scanning-configuration scanOnPush=true
)

REM Build the Docker image
echo Building Docker image...
docker build -t %ECR_REPOSITORY% .

REM Tag the image for ECR
echo Tagging image for ECR...
docker tag %ECR_REPOSITORY%:latest %ECR_URL%:latest

REM Push the image to ECR
echo Pushing image to ECR...
docker push %ECR_URL%:latest

REM Create CloudWatch log group
echo Creating CloudWatch log group...
aws logs create-log-group --log-group-name "/ecs/%TASK_DEFINITION_NAME%" --region %AWS_REGION% >nul 2>&1

REM Create or update the task definition
echo Creating/updating task definition...
REM Create a temporary file for the task definition
(
echo {
echo     "family": "%TASK_DEFINITION_NAME%",
echo     "networkMode": "awsvpc",
echo     "requiresCompatibilities": ["FARGATE"],
echo     "cpu": "256",
echo     "memory": "512",
echo     "executionRoleArn": "arn:aws:iam::%AWS_ACCOUNT_ID%:role/ecsTaskExecutionRole",
echo     "taskRoleArn": "arn:aws:iam::%AWS_ACCOUNT_ID%:role/ecsTaskExecutionRole",
echo     "runtimePlatform": {
echo         "cpuArchitecture": "X86_64",
echo         "operatingSystemFamily": "LINUX"
echo     },
echo     "containerDefinitions": [
echo         {
echo             "name": "it-ops-dashboard",
echo             "image": "%ECR_URL%:latest",
echo             "portMappings": [
echo                 {
echo                     "containerPort": 8080,
echo                     "protocol": "tcp"
echo                 }
echo             ],
echo             "environment": [
echo                 {
echo                     "name": "ENVIRONMENT",
echo                     "value": "production"
echo                 },
echo                 {
echo                     "name": "SECRET_KEY",
echo                     "value": "your-secret-key-here"
echo                 }
echo             ],
echo             "logConfiguration": {
echo                 "logDriver": "awslogs",
echo                 "options": {
echo                     "awslogs-group": "/ecs/%TASK_DEFINITION_NAME%",
echo                     "awslogs-region": "%AWS_REGION%",
echo                     "awslogs-stream-prefix": "ecs"
echo                 }
echo             },
echo             "essential": true
echo         }
echo     ]
echo }
) > task-definition.json

REM Register the task definition
echo Registering task definition...
aws ecs register-task-definition --region %AWS_REGION% --cli-input-json file://task-definition.json

REM Create ECS cluster if it doesn't exist
echo Creating ECS cluster if it doesn't exist...
aws ecs create-cluster --cluster-name %ECS_CLUSTER% --region %AWS_REGION% >nul 2>&1

REM Create or update the service
echo Creating/updating ECS service...

REM Check if service exists and update it, otherwise create new service
aws ecs describe-services --cluster %ECS_CLUSTER% --services %ECS_SERVICE% --region %AWS_REGION% --query 'services[0].status' --output text >nul 2>&1
if %errorlevel% equ 0 (
    echo Updating existing ECS service...
    aws ecs update-service --cluster %ECS_CLUSTER% --service %ECS_SERVICE% --task-definition %TASK_DEFINITION_NAME% --desired-count 1 --region %AWS_REGION%
) else (
    echo Creating new ECS service...
    REM Create a temporary file for the service definition
    (
    echo {
    echo     "cluster": "%ECS_CLUSTER%",
    echo     "serviceName": "%ECS_SERVICE%",
    echo     "taskDefinition": "%TASK_DEFINITION_NAME%",
    echo     "desiredCount": 1,
    echo     "launchType": "FARGATE",
    echo     "networkConfiguration": {
    echo         "awsvpcConfiguration": {
    echo             "subnets": [],
    echo             "securityGroups": [],
    echo             "assignPublicIp": "ENABLED"
    echo         }
    echo     }
    echo }
    ) > service-definition.json
    
    aws ecs create-service --region %AWS_REGION% --cli-input-json file://service-definition.json
)

REM Clean up temporary files
del task-definition.json
del service-definition.json

echo.
echo Deployment completed successfully!
echo Your IT Operations Dashboard is now running on ECS.
echo You can access it using the public IP of your ECS task.
echo.
pause