# PowerShell Script for AWS App Runner Deployment

Write-Host "Starting deployment to AWS App Runner..." -ForegroundColor Green

# Configuration variables
$serviceName = if($env:SERVICE_NAME) { $env:SERVICE_NAME } else { "it-ops-dashboard" }
$repoName = if($env:REPO_NAME) { $env:REPO_NAME } else { "it-ops-dashboard-repo" }
$awsRegion = if($env:AWS_REGION) { $env:AWS_REGION } else { "us-east-1" }
$port = if($env:PORT) { $env:PORT } else { "8080" }

Write-Host "Configuration:" -ForegroundColor Cyan
Write-Host "  Service Name: $serviceName"
Write-Host "  Repository Name: $repoName"
Write-Host "  AWS Region: $awsRegion"
Write-Host "  Port: $port"
Write-Host ""

# Verify AWS credentials
Write-Host "Verifying AWS credentials..." -ForegroundColor Yellow
try {
    $identity = aws sts get-caller-identity --query Account --output text
    if (-not $identity) {
        throw "AWS credentials not configured properly"
    }
    Write-Host "AWS credentials verified. Account: $identity" -ForegroundColor Green
} catch {
    Write-Host "AWS credentials not configured. Please run 'aws configure' first." -ForegroundColor Red
    exit 1
}

# Get AWS Account ID
$accountId = aws sts get-caller-identity --query Account --output text
if (-not $accountId) {
    Write-Host "Unable to retrieve AWS Account ID. Check your AWS configuration." -ForegroundColor Red
    exit 1
}

$ecrUri = "$accountId.dkr.ecr.$awsRegion.amazonaws.com/$repoName"

Write-Host "Creating ECR repository..." -ForegroundColor Yellow
$repoExists = aws ecr describe-repositories --repository-names $repoName --region $awsRegion 2>$null
if ($LASTEXITCODE -ne 0) {
    aws ecr create-repository --repository-name $repoName --region $awsRegion --image-scanning-configuration scanOnPush=true
    if ($LASTEXITCODE -ne 0) {
        Write-Host "Failed to create ECR repository" -ForegroundColor Red
        exit 1
    }
}

Write-Host "Logging in to ECR..." -ForegroundColor Yellow
$loginResult = aws ecr get-login-password --region $awsRegion | docker login --username AWS --password-stdin "$accountId.dkr.ecr.$awsRegion.amazonaws.com"
if ($LASTEXITCODE -ne 0) {
    Write-Host "Failed to login to ECR" -ForegroundColor Red
    exit 1
}

Write-Host "Building Docker image..." -ForegroundColor Yellow
docker build -t $repoName .
if ($LASTEXITCODE -ne 0) {
    Write-Host "Failed to build Docker image" -ForegroundColor Red
    exit 1
}

Write-Host "Tagging image for ECR..." -ForegroundColor Yellow
docker tag "$repoName`:latest" "$ecrUri`:latest"
if ($LASTEXITCODE -ne 0) {
    Write-Host "Failed to tag Docker image" -ForegroundColor Red
    exit 1
}

Write-Host "Pushing image to ECR..." -ForegroundColor Yellow
docker push "$ecrUri`:latest"
if ($LASTEXITCODE -ne 0) {
    Write-Host "Failed to push image to ECR" -ForegroundColor Red
    exit 1
}

# Create App Runner service configuration
Write-Host "Creating App Runner service configuration..." -ForegroundColor Yellow
$appRunnerConfig = @{
    ServiceName = $serviceName
    SourceConfiguration = @{
        ImageRepository = @{
            ImageIdentifier = "$ecrUri`:latest"
            ImageConfiguration = @{
                Port = $port
                RuntimeEnvironmentVariables = @(
                    @{
                        Name = "ENVIRONMENT"
                        Value = "production"
                    },
                    @{
                        Name = "AWS_APPRUNNER_SERVICE"
                        Value = $serviceName
                    }
                )
            }
            ImageRepositoryType = "ECR"
        }
    }
    HealthCheckConfiguration = @{
        Protocol = "HTTP"
        Path = "/"
        HealthyThreshold = 2
        UnhealthyThreshold = 10
    }
}

$configJson = $appRunnerConfig | ConvertTo-Json -Depth 5

# Check if service already exists
Write-Host "Checking if App Runner service exists..." -ForegroundColor Yellow
$serviceList = aws apprunner list-services --region $awsRegion --query "ServiceSummaryList[?ServiceName=='$serviceName']" --output json | ConvertFrom-Json
$serviceExists = $serviceList.Count -gt 0

if ($serviceExists) {
    Write-Host "Updating existing App Runner service..." -ForegroundColor Yellow
    
    # Get the current service ARN
    $serviceArn = aws apprunner list-services --region $awsRegion --query "ServiceSummaryList[?ServiceName=='$serviceName'].ServiceArn" --output text
    Write-Host "Service ARN: $serviceArn" -ForegroundColor Cyan
    
    # Update the service
    $tempFile = "apprunner-service-config-temp.json"
    $configJson | Out-File -FilePath $tempFile -Encoding utf8
    aws apprunner update-service --service-arn $serviceArn --source-configuration file://$tempFile --region $awsRegion
    $result = $LASTEXITCODE
    Remove-Item $tempFile
    
    if ($result -ne 0) {
        Write-Host "Failed to update App Runner service" -ForegroundColor Red
        exit 1
    }
    Write-Host "Service update initiated. Check AWS Console for status." -ForegroundColor Green
} else {
    Write-Host "Creating new App Runner service..." -ForegroundColor Yellow
    
    $tempFile = "apprunner-service-config-temp.json"
    $configJson | Out-File -FilePath $tempFile -Encoding utf8
    aws apprunner create-service --service-name $serviceName --cli-input-json $configJson --region $awsRegion
    $result = $LASTEXITCODE
    Remove-Item $tempFile
    
    if ($result -ne 0) {
        Write-Host "Failed to create App Runner service" -ForegroundColor Red
        exit 1
    }
    Write-Host "Service creation initiated. Check AWS Console for status." -ForegroundColor Green
}

Write-Host ""
Write-Host "Deployment completed!" -ForegroundColor Green
Write-Host "Your IT Operations Dashboard is now being deployed to AWS App Runner." -ForegroundColor Green
Write-Host "You can monitor the deployment status in the AWS Console under App Runner services." -ForegroundColor Green
Write-Host ""
Write-Host "To view your deployed application:" -ForegroundColor Cyan
Write-Host "1. Go to AWS Console"
Write-Host "2. Navigate to App Runner"
Write-Host "3. Find your service ($serviceName)"
Write-Host "4. Copy the service URL"
Write-Host "5. Your application will be available at that URL"