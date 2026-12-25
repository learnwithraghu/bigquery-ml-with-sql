# Console-only ShopSmart demo

Use the Google Cloud console and BigQuery SQL only. No local tools, terminal, CSV upload, connection, or Vertex AI configuration is required. The course covers three examples: regression, classification, and clustering.

## Before you start

- Choose a Google Cloud project with billing enabled. BigQuery queries, storage, and model training can incur charges; see [BigQuery pricing](https://cloud.google.com/bigquery/pricing) and [BigQuery ML pricing](https://cloud.google.com/bigquery-ml/pricing).
- You need permission to create a dataset and jobs, and to create/read tables and models in that dataset. For example, project-level BigQuery User plus BigQuery Data Editor on the dataset can support the model tutorial; dataset creation also requires `bigquery.datasets.create`. An administrator can grant the minimum suitable permissions. See [dataset permissions](https://cloud.google.com/bigquery/docs/datasets#required_permissions) and [model tutorial permissions](https://cloud.google.com/bigquery/docs/create-machine-learning-model#required_permissions).
- Select a location supported by BigQuery ML and appropriate for your organization. The dataset location cannot be changed after creation. All tables and models in this exercise use that dataset. See [locations](https://cloud.google.com/bigquery/docs/locations).

## Create the dataset in the console

1. Open [BigQuery Studio](https://console.cloud.google.com/bigquery) and select the intended project. Note its **project ID**, not its display name.
2. In **Explorer**, find the project, open its actions menu, and choose **Create dataset**.
3. Enter `shopsmart` as the dataset ID. Choose the appropriate location type and location, then select **Create dataset**. Use a dedicated dataset; do not reuse a shared one. If `shopsmart` already exists, use a different dataset ID and replace `shopsmart` in every query as well.
4. Expand the dataset in Explorer. It starts empty. If necessary, refresh Explorer after creating objects.

## Run SQL in BigQuery Studio

1. Open a file below, copy its SQL into the query editor, and replace **every** `YOUR_PROJECT_ID` with the actual project ID. For example, `` `YOUR_PROJECT_ID.shopsmart.customer_snapshots` `` becomes `` `my-project-123.shopsmart.customer_snapshots` ``. Keep the backticks. If you chose a different dataset name, replace `shopsmart` too.
2. Select only the numbered statement you want to run and click **Run**; proceed in order. Review the query validator and query settings/location if a job cannot find the dataset. Results and job details appear in the console.
3. Create and insert data once using [`01_data.sql`](01_data.sql), then run the models in order:

| File | Question | What to inspect |
|---|---|---|
| [`01_data.sql`](01_data.sql) | What data do we have? | 1,200 rows and customers; zero inconsistent outcomes. |
| [`02_regression.sql`](02_regression.sql) | How much might a customer spend? | Held-out error metrics and numeric predictions. |
| [`03_classification.sql`](03_classification.sql) | Who might not order? | Class balance, held-out classification metrics, and churn probabilities. |
| [`04_clustering.sql`](04_clustering.sql) | Which customers behave similarly? | Clustering metrics and profiles of three groups. |

The `CREATE TABLE` statement intentionally fails if the table already exists. `INSERT` adds rows each time it runs; **do not run it twice**. To start over, verify that this is your dedicated demo dataset and delete the demo table in the console before recreating it; models may also need to be retrained. `CREATE OR REPLACE MODEL` overwrites a model with the same name.

The data is deterministic and synthetic: features describe a snapshot on 2026-01-01; labels describe the subsequent 90 days. The formulas intentionally connect past features with future outcomes. This makes the examples teachable but does not demonstrate real-world accuracy. Use the same input features, not the labels, to score a genuinely new snapshot in practice.

## Prepare for a live session

Run the data setup and all three models in advance. Keep the statements in console tabs or saved queries and retain job results as a fallback. Model training is asynchronous from the learner's perspective and may take longer than expected. Refresh Explorer to show the table and models. For conceptual explanations, teaching prompts, result interpretation, and troubleshooting, use the [instructor guide](../../course/instructor-guide.md).

## Clean up

Deleting the dataset is destructive and removes **all** its tables and models, not just the objects created by this tutorial. In Explorer, verify the project and that `shopsmart` is a dedicated demo dataset with nothing you need to keep. Open the dataset's actions menu, choose **Delete**, and follow the console confirmation, including the option to delete its contents if prompted. Verify the dataset no longer appears. Never delete a shared dataset. See [Delete datasets](https://cloud.google.com/bigquery/docs/managing-datasets#deleting-datasets).
