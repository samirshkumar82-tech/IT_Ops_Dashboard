@echo off
REM Comprehensive AWS App Runner Deployment Script for IT Operations Dashboard
REM This script builds and deploys the application to AWS App Runner using ECR

echo Starting deployment to AWS App Runner...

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
set SERVICE_NAME=%SERVICE_NAME%
if "%SERVICE_NAME%"=="" set SERVICE_NAME=it-ops-dashboard

set REPO_NAME=%REPO_NAME%
if "%REPO_NAME%"=="" set REPO_NAME=it-ops-dashboard-repo

set AWS_REGION=%AWS_REGION%
if "%AWS_REGION%"=="" set AWS_REGION=us-east-1

set PORT=%PORT%
if "%PORT%"=="" set PORT=8080

echo Configuration:
echo   Service Name: %SERVICE_NAME%
echo   Repository Name: %REPO_NAME%
echo   AWS Region: %AWS_REGION%
echo   Port: %PORT%
echo.

REM Verify AWS credentials
echo Verifying AWS credentials...
aws sts get-caller-identity >nul 2>&1
if %errorlevel% neq 0 (
    echo AWS credentials not configured. Please run 'aws configure' first.
    exit /b 1
)

REM Get AWS Account ID
for /f %%i in ('aws sts get-caller-identity --query AccountId --output text 2^>nul') do set ACCOUNT_ID=%%i
if "%ACCOUNT_ID%"=="" (
    echo Unable to retrieve AWS Account ID. Check your AWS configuration.
    exit /b 1
)

set ECR_URI=%ACCOUNT_ID%.dkr.ecr.%AWS_REGION%.amazonaws.com/%REPO_NAME%

echo Creating ECR repository...
aws ecr describe-repositories --repository-names %REPO_NAME% --region %AWS_REGION% >nul 2>&1
if %errorlevel% neq 0 (
    aws ecr create-repository --repository-name %REPO_NAME% --region %AWS_REGION% --image-scanning-configuration scanOnPush=true
    if %errorlevel% neq 0 (
        echo Failed to create ECR repository
        exit /b 1
    )
)

echo Logging in to ECR...
aws ecr get-login-password --region %AWS_REGION% | docker login --username AWS --password-stdin %ACCOUNT_ID%.dkr.ecr.%AWS_REGION%.amazonaws.com
if %errorlevel% neq 0 (
    echo Failed to login to ECR
    exit /b 1
)

echo Building Docker image...
docker build -t %REPO_NAME% .
if %errorlevel% neq 0 (
    echo Failed to build Docker image
    exit /b 1
)

echo Tagging image for ECR...
docker tag %REPO_NAME%:latest %ECR_URI%:latest
if %errorlevel% neq 0 (
    echo Failed to tag Docker image
    exit /b 1
)

echo Pushing image to ECR...
docker push %ECR_URI%:latest
if %errorlevel% neq 0 (
    echo Failed to push image to ECR
    exit /b 1
)

REM Create App Runner service configuration
echo Creating App Runner service configuration...
(
echo {
echo     "ServiceName": "%SERVICE_NAME%",
echo     "SourceConfiguration": {
echo         "ImageRepository": {
echo             "ImageIdentifier": "%ECR_URI%:latest",
echo             "ImageConfiguration": {
echo                 "Port": "%PORT%",
echo                 "RuntimeEnvironmentVariables": [
echo                     {
echo                         "Name": "ENVIRONMENT",
echo                         "Value": "production"
echo                     },
echo                     {
echo                         "Name": "AWS_APPRUNNER_SERVICE",
echo                         "Value": "%SERVICE_NAME%"
echo                     }
echo                 ]
echo             },
echo             "ImageRepositoryType": "ECR"
echo         }
echo     },
echo     "HealthCheckConfiguration": {
echo         "Protocol": "HTTP",
echo         "Path": "/",
echo         "HealthyThreshold": 2,
echo         "UnhealthyThreshold": 10
echo     }
echo }
) > apprunner-service-config.json

REM Check if service already exists
echo Checking if App Runner service exists...
aws apprunner list-services --region %AWS_REGION% --query 'ServiceSummaryList[?ServiceName==`%SERVICE_NAME%`]' --output text >nul 2>&1
set SERVICE_EXISTS=%errorlevel%

if %SERVICE_EXISTS% equ 0 (
    echo Updating existing App Runner service...
    REM Get the current service ARN
    for /f "tokens=*" %%i in ('aws apprunner list-services --region %AWS_REGION% --query "ServiceSummaryList[?ServiceName=='%SERVICE_NAME%'].ServiceArn" --output text') do set SERVICE_ARN=%%i
    echo Service ARN: %SERVICE_ARN%
    
    REM Update the service
    aws apprunner update-service --service-arn %SERVICE_ARN% --source-configuration file://apprunner-service-config.json --region %AWS_REGION%
    if %errorlevel% neq 0 (
        echo Failed to update App Runner service
        del apprunner-service-config.json
        exit /b 1
    )
    echo Service update initiated. Check AWS Console for status.
) else (
    echo Creating new App Runner service...
    aws apprunner create-service --service-name %SERVICE_NAME% --cli-input-json file://apprunner-service-config.json --region %AWS_REGION%
    if %errorlevel% neq 0 (
        echo Failed to create App Runner service
        del apprunner-service-config.json
        exit /b 1
    )
    echo Service creation initiated. Check AWS Console for status.
)

REM Clean up
del apprunner-service-config.json

echo.
echo Deployment completed!
echo Your IT Operations Dashboard is now being deployed to AWS App Runner.
echo You can monitor the deployment status in the AWS Console under App Runner services.
echo.
echo To view your deployed application:
echo 1. Go to AWS Console
echo 2. Navigate to App Runner
echo 3. Find your service (%SERVICE_NAME%)
echo 4. Copy the service URL
echo 5. Your application will be available at that URL
echo.
pause