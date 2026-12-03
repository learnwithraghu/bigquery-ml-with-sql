#!/usr/bin/env bash
# Usage: bash run_sql.sh path/to/file.sql
# Substitutes ${PROJECT_ID}, ${DATASET}, ${LOCATION}, ${CONNECTION} and runs the file with bq.
set -euo pipefail
: "${PROJECT_ID:?source 00_setup/config.sh first}"
: "${DATASET:?source 00_setup/config.sh first}"
: "${LOCATION:?source 00_setup/config.sh first}"
CONNECTION="${CONNECTION:-gemini_conn}"
export PROJECT_ID DATASET LOCATION CONNECTION
envsubst '${PROJECT_ID} ${DATASET} ${LOCATION} ${CONNECTION}' < "$1" \
  | bq query --project_id="$PROJECT_ID" --location="$LOCATION" --use_legacy_sql=false --max_rows=20
