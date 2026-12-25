# ShopSmart Demo: BigQuery ML with SQL

> **Legacy demos:** The instructions below describe the previous CLI-based course. For the current console-only regression, classification, and clustering workflow, use the [console demo guide](console/README.md).

This presenter-run demo follows a fictional online store, ShopSmart, from an empty BigQuery dataset to several machine-learning use cases. You will create synthetic customer, product, order, and review data, explore it with SQL, then train or call models for churn, sales forecasting, customer segments, product recommendations, and review analysis.

The folders are numbered in the order you should work through them. Each folder README explains the question it answers, what its script does, what to look for in the results, and any prerequisites.

## What you will build

| Folder | Question | What the demo teaches |
|---|---|---|
| [`00_setup`](00_setup/) | Where will the demo live? | Configure a Google Cloud project, enable APIs, and create a BigQuery dataset. |
| [`01_data`](01_data/) | What data will we learn from? | Generate synthetic ShopSmart tables with SQL and load an optional CSV with `bq`. |
| [`02_bigquery_features`](02_bigquery_features/) | How do we explore and prepare data efficiently? | Inspect partitioning, create a reusable sales view, use window functions, and query metadata. |
| [`03_churn_classification`](03_churn_classification/) | Which customers may stop ordering? | Define a future-outcome label, train a classifier, evaluate it, and rank predictions. |
| [`04_sales_forecasting`](04_sales_forecasting/) | What could daily revenue look like next month? | Train an `ARIMA_PLUS` time-series model and inspect forecasts and anomalies. |
| [`05_customer_segmentation`](05_customer_segmentation/) | Which customers have similar purchasing patterns? | Use RFM features and `KMEANS` to form and profile customer groups. |
| [`06_recommendations`](06_recommendations/) | Which products might interest each customer? | Use purchase counts as implicit feedback for matrix-factorization recommendations. |
| [`07_generative_ai`](07_generative_ai/) | What themes appear in customer reviews? | Call a Gemini model through a BigQuery remote model to classify and summarize text. |
| [`08_cleanup`](08_cleanup/) | How do we remove the demo resources? | Delete the demo dataset and its tables/models, and remove the configured connection. |

## Requirements

- A Google Cloud project with billing enabled and permission to use BigQuery.
- The `gcloud` and `bq` command-line tools, authenticated for that project.
- Permission to enable APIs and create a dataset. The generative-AI demo additionally needs a BigQuery Cloud resource connection and permission to grant its service account access to Vertex AI.
- A terminal for the scripts, or BigQuery Studio if you prefer to paste and run SQL yourself.

The examples create synthetic data using `RAND()`. Row counts and model results vary from run to run; they are for learning the workflow, not for measuring real business performance.

## Prepare the project

Run these commands from the repository's `demo/` directory:

```bash
cp 00_setup/config.sh.example 00_setup/config.sh
# Edit 00_setup/config.sh with your project ID and preferred BigQuery location.
source 00_setup/config.sh
bash 00_setup/setup.sh
```

`setup.sh` enables the BigQuery, BigQuery Connection, and Vertex AI APIs, then creates the configured dataset. Review the project and location in `config.sh` before running it.

## Run the demos

With the configuration sourced in the same terminal:

```bash
bash run_sql.sh 01_data/01_generate_data.sql
bash 01_data/02_load_csv.sh       # Optional CSV-loading example
bash run_sql.sh 02_bigquery_features/features.sql
bash run_sql.sh 03_churn_classification/churn.sql
bash run_sql.sh 04_sales_forecasting/forecast.sql
bash run_sql.sh 05_customer_segmentation/segments.sql
bash run_sql.sh 06_recommendations/recommend.sql
```

Run the numbered folders in order. The feature demo creates `daily_sales`, which the forecasting demo uses. The model demos depend on the tables made in `01_data`. Some model-training jobs may take several minutes; for a class or workshop, prepare the project and data beforehand and keep completed results available.

The generative-AI demo is optional and needs additional setup. From `demo/`, after reviewing the permissions it grants:

```bash
bash 07_generative_ai/setup_connection.sh
bash run_sql.sh 07_generative_ai/genai.sql
```

The SQL runner replaces `${PROJECT_ID}`, `${DATASET}`, `${LOCATION}`, and `${CONNECTION}` in a file, then submits it with `bq query`. Alternatively, open a SQL file in BigQuery Studio and replace those placeholders with your own values. The dataset defaults to `shopsmart`; the actual values are controlled by `00_setup/config.sh`.

## Clean up

When finished, verify the configured project, dataset, and connection before running the cleanup script. It deletes the entire configured dataset and the configured connection:

```bash
bash 08_cleanup/cleanup.sh
```

The script asks for confirmation. Use a dataset and connection dedicated to this demo; do not confirm if either contains resources you need to keep or is shared with another workload.
