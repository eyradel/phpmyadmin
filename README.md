# phpMyAdmin Docker app for Google Cloud Run

This project packages phpMyAdmin to run locally via Docker Compose and deploys to Google Cloud Run using Artifact Registry and Cloud Build.

## Prerequisites
- Docker Desktop installed
- Google Cloud SDK (`gcloud`) authenticated: `gcloud auth login`
- A Google Cloud project selected: `gcloud config set project YOUR_PROJECT_ID`
- Artifact Registry repository created (once):
  - `gcloud artifacts repositories create dockerapps --repository-format=docker --location=us-central1`

## Local development
1. Copy env file:
   - Copy `env.example` to `.env` and adjust if needed.
2. Start services:
   - `docker compose up -d`
3. Open phpMyAdmin:
   - http://localhost:8080
   - If using the bundled MySQL, server is `mysql`, user/password from `.env`.

## Build and push to Google Cloud
Two options:

### Option A: Cloud Build (recommended)
- Submit build and push to Artifact Registry:
  - `gcloud builds submit --config cloudbuild.yaml --substitutions=_REGION=us-central1,_REPO=dockerapps,_IMAGE=phpmyadmin`
- The image will be pushed to: `us-central1-docker.pkg.dev/PROJECT_ID/dockerapps/phpmyadmin:latest`

### Option B: Manual docker build & push
- Build:
  - `docker build -t us-central1-docker.pkg.dev/PROJECT_ID/dockerapps/phpmyadmin:latest .`
- Configure auth:
  - `gcloud auth configure-docker us-central1-docker.pkg.dev`
- Push:
  - `docker push us-central1-docker.pkg.dev/PROJECT_ID/dockerapps/phpmyadmin:latest`

## Deploy to Cloud Run
Use the included Windows script from this folder (PowerShell or CMD):

```
deploy-cloud-run.bat YOUR_PROJECT_ID us-central1 dockerapps phpmyadmin latest
```

- The service will listen on port 8080 and allow choosing servers in the UI (`PMA_ARBITRARY=1`).
- For Cloud SQL or private databases, configure networking (e.g., Serverless VPC Access) and set `PMA_HOST` appropriately. If `PMA_HOST` is not set, you can enter connection details directly in the phpMyAdmin login page.

## Environment variables
- `PMA_ARBITRARY` (default: `1`) – allow entering any MySQL server in UI
- `PMA_HOST` – set to default host to auto-connect (optional)
- `PORT` (default: `8080`) – Cloud Run/compose port
- MySQL vars for local compose (`MYSQL_ROOT_PASSWORD`, `MYSQL_DATABASE`, `MYSQL_USER`, `MYSQL_PASSWORD`)

## Notes
- The Dockerfile sets `APACHE_PORT=8080` for Cloud Run compatibility.
- For public Cloud SQL, authorize your Cloud Run egress IP or use Cloud SQL Auth Proxy/connector (not covered here).
