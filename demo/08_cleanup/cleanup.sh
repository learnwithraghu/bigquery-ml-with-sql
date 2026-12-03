#!/usr/bin/env bash
# Deletes the demo dataset (with all tables and models) and the connection.
set -euo pipefail
: "${PROJECT_ID:?source ../00_setup/config.sh first}"
: "${LOCATION:?source ../00_setup/config.sh first}"
: "${DATASET:?source ../00_setup/config.sh first}"
CONNECTION="${CONNECTION:-gemini_conn}"

read -r -p "Delete ${PROJECT_ID}:${DATASET} and connection ${CONNECTION}? [y/N] " ans
[[ "$ans" == "y" ]] || exit 0
bq rm -r -f -d "${PROJECT_ID}:${DATASET}"
bq rm --connection -f "${PROJECT_ID}.${LOCATION}.${CONNECTION}" || true
