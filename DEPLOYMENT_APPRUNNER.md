# AWS App Runner Deployment Guide for IT Operations Dashboard

This guide provides instructions for deploying the IT Operations Dashboard application to AWS App Runner.

## What is AWS App Runner?

AWS App Runner is a fully managed service that makes it easy for developers to quickly deploy containerized applications without having to provision or manage infrastructure. It automatically handles load balancing, instance scaling, and security groups.

## Prerequisites

Before deploying to AWS App Runner, ensure you have the following:

1. **AWS Account** with appropriate permissions
2. **AWS CLI** installed and configured (`aws configure`)
3. **Docker** installed and running
4. **App Runner permissions** in your IAM role

## Deployment Steps

### Using the Comprehensive Deployment Script (Recommended)

1. Open Command Prompt or PowerShell as Administrator
2. Navigate to the project directory:
   ```cmd
   cd c:\Users\Samir Kumar\Downloads\Automation\IT_Ops_Dashboard
   ```

3. Run the comprehensive deployment script:
   ```cmd
   deploy_apprunner_comprehensive.bat
   ```

4. The script will use default settings. To customize, set environment variables before running:
   ```cmd
   set SERVICE_NAME=your-service-name
   set REPO_NAME=your-repo-name
   set AWS_REGION=your-region
   deploy_apprunner_comprehensive.bat
   ```

### Configuration Variables

You can customize the deployment using these environment variables:

- `SERVICE_NAME`: Name of the App Runner service (default: `it-ops-dashboard`)
- `REPO_NAME`: Name of the ECR repository (default: `it-ops-dashboard-repo`)
- `AWS_REGION`: AWS region (default: `us-east-1`)
- `PORT`: Port number the application runs on (default: `8080`)

## Alternative Deployment Methods

### Manual Deployment via AWS Console

1. Build and push your Docker image to ECR manually
2. Go to the AWS Console
3. Navigate to App Runner
4. Click "Create service"
5. Choose "Container image" as source
6. Provide the ECR image URI
7. Set the port to 8080
8. Configure environment variables if needed
9. Complete the service creation

### Using the apprunner.yaml file

The project includes an `apprunner.yaml` file that can be used with AWS Copilot or other tools that support App Runner configuration files.

## Architecture

The deployment creates:

1. An ECR repository to store the Docker image
2. An App Runner service that automatically scales based on traffic
3. Automatic load balancing and health checks
4. Automatic HTTPS certificate management

## Accessing Your Application

After deployment completes:

1. Go to the App Runner console in AWS
2. Find your service
3. Copy the service URL
4. Your application will be accessible at that URL
5. The application runs on port 8080 within the container

## Environment Variables

The application recognizes these environment variables:

- `AWS_APPRUNNER_SERVICE`: Set to the service name when running on App Runner
- `ENVIRONMENT`: Set to 'production' in the deployed environment
- `SECRET_KEY`: Used for Flask session management (should be set in the App Runner console for security)

## Database Configuration

The application is configured to use `/tmp/it_ops.db` when running on App Runner (ephemeral storage). Note that:

- Data will be lost when the container restarts
- For persistent data, consider using AWS RDS with environment variables
- The database is recreated when the application starts

## Security Considerations

- App Runner automatically provides HTTPS
- The application uses environment variables for configuration
- For production, consider setting the SECRET_KEY in the App Runner console
- App Runner handles security groups automatically

## Scaling

App Runner automatically scales your application based on incoming traffic. You can configure minimum and maximum instances in the App Runner console if needed.

## Monitoring and Logs

- Application logs are available in CloudWatch
- App Runner provides built-in health monitoring
- You can set up custom metrics and alarms

## Updating Your Application

To update your application:

1. Make changes to the code
2. Run the deployment script again
3. App Runner will automatically deploy the new version with zero downtime

## Troubleshooting

If deployment fails:

1. Verify AWS CLI is configured: `aws sts get-caller-identity`
2. Check Docker is running
3. Ensure you have App Runner and ECR permissions
4. Review the error messages in the script output
5. Check the App Runner console for detailed deployment logs

## Cost Considerations

App Runner charges based on:
- Request duration (time to process requests)
- Request count
- Memory and CPU used
- Data transfer

App Runner automatically scales down to zero when there's no traffic, which can save costs during low-usage periods.

## Cleanup

To remove the deployed resources:

1. Delete the App Runner service
2. Delete the ECR repository and images
3. Delete any associated CloudWatch logs if needed