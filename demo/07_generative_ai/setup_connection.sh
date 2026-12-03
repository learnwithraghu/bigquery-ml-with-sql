#!/usr/bin/env bash
# Creates a Cloud resource connection and grants it access to Vertex AI.
set -euo pipefail
: "${PROJECT_ID:?source ../00_setup/config.sh first}"
: "${LOCATION:?source ../00_setup/config.sh first}"
CONNECTION="${CONNECTION:-gemini_conn}"

bq mk --connection --location="$LOCATION" --project_id="$PROJECT_ID" \
  --connection_type=CLOUD_RESOURCE "$CONNECTION" || echo "Connection already exists"

SA=$(bq show --connection --format=json "${PROJECT_ID}.${LOCATION}.${CONNECTION}" \
  | python3 -c 'import sys,json; print(json.load(sys.stdin)["cloudResource"]["serviceAccountId"])')

gcloud projects add-iam-policy-binding "$PROJECT_ID" \
  --member="serviceAccount:${SA}" --role="roles/aiplatform.user" --condition=None

echo "Connection service account: ${SA} (IAM can take ~1 min to propagate)"
