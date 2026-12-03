# Demo: ShopSmart – ML with just SQL in BigQuery

Presenter-run demo. Everything is created from scratch in your own project: a dataset, synthetic data, then models.

## Folder map

| Folder | What it shows | Real-world use case |
|--------|---------------|---------------------|
| `00_setup` | Project config, APIs, dataset creation | – |
| `01_data` | Synthetic data via SQL + CSV load with `bq load` | – |
| `02_bigquery_features` | Partitioning, clustering, views, INFORMATION_SCHEMA, dry-run | Warehouse basics |
| `03_churn_classification` | `BOOSTED_TREE_CLASSIFIER`, evaluate, explain, predict | Retention campaign |
| `04_sales_forecasting` | `ARIMA_PLUS`, forecast, anomaly detection | Demand planning |
| `05_customer_segmentation` | `KMEANS` | Marketing segments |
| `06_recommendations` | `MATRIX_FACTORIZATION`, `ML.RECOMMEND` | Product recommendations |
| `07_generative_ai` | Gemini remote model, `ML.GENERATE_TEXT` | Review sentiment & summaries |
| `08_cleanup` | Delete everything | – |

## How to run

```bash
cd demo
cp 00_setup/config.sh.example 00_setup/config.sh   # edit PROJECT_ID / LOCATION
source 00_setup/config.sh
bash 00_setup/setup.sh          # enables APIs, creates dataset
bash run_sql.sh 01_data/01_generate_data.sql      # run any .sql file
```

`run_sql.sh` substitutes `${PROJECT_ID}`, `${DATASET}`, `${LOCATION}`, `${CONNECTION}` in a SQL file and runs it with `bq query`.
Alternatively paste the SQL into BigQuery Studio, replacing `${PROJECT_ID}` and `${DATASET}` (default `shopsmart`).

Run folders in numeric order; `03`–`07` depend on `01_data`. All data is synthetic and uses `RAND()` – numbers will vary per run.
