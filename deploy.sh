#!/usr/bin/env bash
set -euo pipefail

cd "$(dirname "${BASH_SOURCE[0]}")"

PROJECT_ID="project-2174caa4-1460-43f0-820"
REGION="us-central1"
SERVICE="capstone"
SERVICE_ACCOUNT="capston-web@${PROJECT_ID}.iam.gserviceaccount.com"

if ! command -v gcloud >/dev/null 2>&1; then
    echo "Google Cloud CLI is not installed."
    exit 1
fi

if [[ ! -f cloudrun.env.yaml ]]; then
    echo "Missing cloudrun.env.yaml."
    exit 1
fi

gcloud run deploy "$SERVICE" \
    --project "$PROJECT_ID" \
    --region "$REGION" \
    --source . \
    --service-account "$SERVICE_ACCOUNT" \
    --allow-unauthenticated \
    --env-vars-file cloudrun.env.yaml \
    --cpu 1 \
    --memory 1Gi \
    --concurrency 8 \
    --max-instances 3 \
    --timeout 300

SERVICE_URL="$(
    gcloud run services describe "$SERVICE" \
        --project "$PROJECT_ID" \
        --region "$REGION" \
        --format="value(status.url)"
)"

echo "Website: $SERVICE_URL"