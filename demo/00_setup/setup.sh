#!/usr/bin/env bash
# Enables required APIs and creates the demo dataset.
set -euo pipefail
: "${PROJECT_ID:?source config.sh first}"
: "${LOCATION:?source config.sh first}"
: "${DATASET:?source config.sh first}"

gcloud config set project "$PROJECT_ID"
gcloud services enable bigquery.googleapis.com bigqueryconnection.googleapis.com aiplatform.googleapis.com

bq --location="$LOCATION" mk --dataset \
  --description "BigQuery ML demo - ShopSmart" "${PROJECT_ID}:${DATASET}" || echo "Dataset already exists"

bq ls --project_id="$PROJECT_ID"
