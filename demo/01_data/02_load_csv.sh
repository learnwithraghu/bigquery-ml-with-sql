#!/usr/bin/env bash
# Shows loading a local CSV file into BigQuery with the bq CLI (schema auto-detected).
set -euo pipefail
: "${PROJECT_ID:?source ../00_setup/config.sh first}"
: "${DATASET:?source ../00_setup/config.sh first}"
cd "$(dirname "$0")"

bq load --replace --source_format=CSV --skip_leading_rows=1 --autodetect \
  "${PROJECT_ID}:${DATASET}.holidays" holidays.csv

bq head -n 5 "${PROJECT_ID}:${DATASET}.holidays"
