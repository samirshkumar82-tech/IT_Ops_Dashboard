@echo off
REM Deployment script for IT Operations Dashboard to Google Cloud Run

REM Set your Google Cloud project ID
set PROJECT_ID=gen-lang-client-0580005948
set SERVICE_NAME=it-ops-dashboard
set REGION=us-central1

REM Enable required APIs
gcloud services enable run.googleapis.com --project=%PROJECT_ID%
gcloud services enable cloudbuild.googleapis.com --project=%PROJECT_ID%

REM Build and deploy the service
gcloud run deploy %SERVICE_NAME% ^
  --source . ^
  --platform managed ^
  --region %REGION% ^
  --project %PROJECT_ID% ^
  --allow-unauthenticated ^
  --port 8080 ^
  --max-instances 1

echo Deployment completed! Your service is available at:
gcloud run services list --platform managed --region %REGION% --project %PROJECT_ID%