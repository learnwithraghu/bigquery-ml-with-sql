# 01 — Create and load the ShopSmart data

## Purpose

Create the small, fictional e-commerce dataset used by every modeling demo. This gives us a consistent example without needing access to real customer information.

## What the scripts do

- `01_generate_data.sql` creates four tables:
  - `products`: 200 products across a handful of categories.
  - `customers`: 10,000 synthetic customers with country, signup channel, signup date, and support-ticket fields.
  - `orders`: roughly 60,000 generated orders, partitioned by `order_date` and clustered by `customer_id`.
  - `reviews`: a random sample of orders with a rating and generated review text.
- `02_load_csv.sh` loads the included `holidays.csv` file into a `holidays` table using `bq load` with schema autodetection. This is a separate example of loading a local file; the forecasting model in this repository uses its configured US holiday region and does not read this table.

The generated orders span dates from 2024-01-01 through 2025-12-30. `RAND()` is used to vary customers, order volume, and reviews, so exact row counts differ between runs.

## Run the scripts

From the `demo/` directory, after sourcing `00_setup/config.sh`:

```bash
bash run_sql.sh 01_data/01_generate_data.sql
bash 01_data/02_load_csv.sh   # Optional: demonstrate loading a CSV file
```

The first script replaces the four tables if they already exist. The CSV script replaces the `holidays` table on each run.

## What to inspect

In BigQuery Studio, open the dataset and inspect the table schemas and previews. Check the `orders` table details to see its date partitioning and customer clustering. The final query in `01_generate_data.sql` reports row counts; treat them as approximate because the data is random.

**Teaching point:** SQL can create and transform a useful practice dataset, but realistic-looking synthetic data is still not real-world evidence. Metrics from models trained on it only demonstrate how the workflow works.
