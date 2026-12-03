# 07 — Analyze reviews with generative AI in SQL

## Business question

Can we summarize customer feedback and identify sentiment or recurring topics without manually reading every review?

## Prerequisites and permissions

This is the only demo that calls a generative AI service. It requires the Vertex AI API, a BigQuery Cloud resource connection in the same location as the dataset, and appropriate IAM permissions. Review `setup_connection.sh` before running it: the script creates a connection and grants its service account the `roles/aiplatform.user` role in the configured project. Use a project where you are authorized to grant that access.

Model names and response formats change over time. The SQL currently uses the `gemini-2.0-flash` endpoint; confirm that it is available for your project and update the endpoint according to current Vertex AI documentation if needed.

## What the demo does

1. Creates a remote BigQuery model that refers to Gemini through the configured connection.
2. Calls `ML.GENERATE_TEXT` on up to 10 reviews to request sentiment and a short topic.
3. Combines low-rated review text and requests a summary of complaints and possible fixes.

Generated responses are suggestions, not verified facts. Review outputs before using them to make product, customer, or policy decisions. The calls can incur Vertex AI charges based on current service pricing; use the small teaching sample rather than sending a large dataset.

## Set up and run

From the `demo/` directory, after sourcing `00_setup/config.sh` and creating the review data:

```bash
bash 07_generative_ai/setup_connection.sh
bash run_sql.sh 07_generative_ai/genai.sql
```

The connection script prints the service account and notes that IAM changes can take time to propagate. If an access error occurs immediately after granting permission, wait briefly and retry. If it persists, check the project, location, connection, and IAM configuration rather than repeatedly running the script.

## What to look for

Inspect the prompts, the generated text, and how the response is returned in `ml_generate_text_llm_result`. Ask whether the output is specific, supported by the review text, and useful to the team. The shortcut using `AI.GENERATE` in the SQL file is commented out and is only an alternative when supported in the project.
