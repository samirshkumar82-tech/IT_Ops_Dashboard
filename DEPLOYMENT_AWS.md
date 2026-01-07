# AWS Deployment Guide for IT Operations Dashboard

This guide provides instructions for deploying the IT Operations Dashboard application to AWS using ECS (Elastic Container Service) and ECR (Elastic Container Registry).

## Prerequisites

Before deploying to AWS, ensure you have the following:

1. **AWS Account** with appropriate permissions
2. **AWS CLI** installed and configured (`aws configure`)
3. **Docker** installed and running
4. **Administrator permissions** for ECS, ECR, and related services

## Deployment Steps

### Option 1: Using the Windows Batch Script (Recommended for Windows)

1. Open Command Prompt or PowerShell as Administrator
2. Navigate to the project directory:
   ```cmd
   cd c:\Users\Samir Kumar\Downloads\Automation\IT_Ops_Dashboard
   ```

3. Run the deployment script:
   ```cmd
   deploy_ecs.bat
   ```

4. The script will use default settings. To customize, set environment variables before running:
   ```cmd
   set ECR_REPOSITORY=your-repo-name
   set AWS_REGION=your-region
   set ECS_CLUSTER=your-cluster-name
   deploy_ecs.bat
   ```

### Option 2: Using the Shell Script (For Linux/Mac or Git Bash on Windows)

1. Open terminal in the project directory
2. Make the script executable:
   ```bash
   chmod +x deploy_ecs.sh
   ```

3. Run the deployment script:
   ```bash
   ./deploy_ecs.sh
   ```

4. To customize settings, set environment variables:
   ```bash
   export ECR_REPOSITORY=your-repo-name
   export AWS_REGION=your-region
   export ECS_CLUSTER=your-cluster-name
   ./deploy_ecs.sh
   ```

## Configuration Variables

You can customize the deployment using these environment variables:

- `ECR_REPOSITORY`: Name of the ECR repository (default: `it-ops-dashboard`)
- `AWS_REGION`: AWS region (default: `us-east-1`)
- `ECS_CLUSTER`: Name of the ECS cluster (default: `it-ops-cluster`)
- `ECS_SERVICE`: Name of the ECS service (default: `it-ops-service`)
- `TASK_DEFINITION_NAME`: Name of the task definition (default: `it-ops-dashboard-task`)

## Architecture

The deployment creates:

1. An ECR repository to store the Docker image
2. An ECS cluster to run the container
3. An ECS service to maintain the desired count of tasks
4. A task definition that defines how to run the container
5. CloudWatch log groups for application logs

## Accessing Your Application

After deployment completes:

1. Go to the ECS console in AWS
2. Find your cluster and service
3. Look for the running task
4. The application will be accessible via the public IP of the task
5. The application runs on port 8080

## Security Considerations

- The application uses ephemeral storage in the container
- Database data will be lost when the container stops
- For persistent data, consider using RDS instead of SQLite
- The SECRET_KEY is set in the task definition

## Troubleshooting

If deployment fails:

1. Verify AWS CLI is configured: `aws sts get-caller-identity`
2. Check Docker is running
3. Ensure you have appropriate IAM permissions
4. Review the error messages in the script output

## Cleanup

To remove the deployed resources:

1. Delete the ECS service
2. Delete the ECS cluster (if not needed for other services)
3. Delete the ECR repository and images
4. Delete the CloudWatch log groups

## Cost Considerations

Running this application on AWS Fargate will incur charges based on:
- vCPU and memory usage
- Storage in ECR
- Data transfer
- CloudWatch logs

Monitor your AWS billing to manage costs appropriately.