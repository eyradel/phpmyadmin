@echo off
setlocal enabledelayedexpansion

REM Usage:
REM   deploy-cloud-run.bat ^
REM     <PROJECT_ID> <REGION> <REPO> <SERVICE_NAME> [IMAGE_TAG]
REM Example:
REM   deploy-cloud-run.bat my-project us-central1 dockerapps phpmyadmin latest

if "%~4"=="" (
  echo Usage: %~nx0 ^<PROJECT_ID^> ^<REGION^> ^<REPO^> ^<SERVICE_NAME^> [IMAGE_TAG]
  exit /b 1
)

set PROJECT_ID=%~1
set REGION=%~2
set REPO=%~3
set SERVICE_NAME=%~4
set IMAGE_TAG=%~5
if "%IMAGE_TAG%"=="" set IMAGE_TAG=latest

set IMAGE_URI=%REGION%-docker.pkg.dev/%PROJECT_ID%/%REPO%/%SERVICE_NAME%:%IMAGE_TAG%

REM Enable required services (idempotent)
call gcloud services enable run.googleapis.com artifactregistry.googleapis.com --project %PROJECT_ID%

REM Deploy to Cloud Run
call gcloud run deploy %SERVICE_NAME% ^
  --project %PROJECT_ID% ^
  --region %REGION% ^
  --image %IMAGE_URI% ^
  --platform managed ^
  --allow-unauthenticated ^
  --port 8080 ^
  --set-env-vars=PORT=8080,PMA_ARBITRARY=1

if errorlevel 1 (
  echo Deployment failed.
  exit /b 1
) else (
  echo Deployment succeeded.
)
