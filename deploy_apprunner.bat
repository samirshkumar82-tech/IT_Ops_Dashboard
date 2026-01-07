@echo off
REM AWS App Runner deployment script for IT Operations Dashboard

REM Prerequisites:
REM - AWS CLI installed and configured
REM - AWS App Runner and ECR permissions
REM - Docker installed

REM Set variables
set SERVICE_NAME=it-ops-dashboard
set REPO_NAME=it-ops-dashboard-repo
set AWS_REGION=us-east-1

echo Starting AWS App Runner deployment...

REM Create ECR repository
aws ecr create-repository --repository-name %REPO_NAME% --region %AWS_REGION%

REM Get login token for ECR
for /f %%i in ('aws sts get-caller-identity --query AccountId --output text') do set ACCOUNT_ID=%%i
aws ecr get-login-password --region %AWS_REGION% | docker login --username AWS --password-stdin %ACCOUNT_ID%.dkr.ecr.%AWS_REGION%.amazonaws.com

REM Build and tag Docker image
docker build -t %REPO_NAME% .
docker tag %REPO_NAME%:latest %ACCOUNT_ID%.dkr.ecr.%AWS_REGION%.amazonaws.com/%REPO_NAME%:latest

REM Push image to ECR
docker push %ACCOUNT_ID%.dkr.ecr.%AWS_REGION%.amazonaws.com/%REPO_NAME%:latest

echo Deployment configuration created. To complete the deployment:
echo 1. Go to AWS Console
echo 2. Navigate to App Runner
echo 3. Click "Create service"
echo 4. Select "Container image" as source
echo 5. Use the ECR image URI: %ACCOUNT_ID%.dkr.ecr.%AWS_REGION%.amazonaws.com/%REPO_NAME%:latest
echo 6. Set port to 8080
echo 7. Complete the service creation process

pause