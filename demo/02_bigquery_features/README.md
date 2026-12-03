# 02 — Explore BigQuery features with ShopSmart

## Purpose

Before training models, explore the orders and products as warehouse data. This demo shows how table design, reusable queries, and metadata help us understand and prepare data.

## What `features.sql` demonstrates

Run its statements one at a time:

1. **Partition filtering:** count orders for one month, then compare with a full-table count. Inspect the bytes-processed estimate and job details. Filtering the partition column can limit scanned partitions; exact bytes depend on the data and query.
2. **A reusable view:** create `daily_sales`, which summarizes daily revenue and order count. The forecasting demo depends on this view.
3. **A window function:** calculate a seven-day moving average of daily revenue. This is a simple example of a SQL-derived measure.
4. **Dataset metadata:** query `INFORMATION_SCHEMA.TABLE_STORAGE` for table row counts and sizes.
5. **A business aggregation:** join orders to products to compare revenue across categories.

The `orders` table was created in `01_data` with date partitioning and customer clustering.

## Run it

From the `demo/` directory, after sourcing `00_setup/config.sh`:

```bash
bash run_sql.sh 02_bigquery_features/features.sql
```

For teaching, open `features.sql` in BigQuery Studio and execute the statements individually so learners can compare each result. A dry run can estimate query processing without executing a query:

```bash
bq query --use_legacy_sql=false --dry_run \
  'SELECT COUNT(*) FROM `PROJECT_ID.shopsmart.orders` WHERE order_date BETWEEN DATE "2025-06-01" AND DATE "2025-06-30"'
```

Replace `PROJECT_ID` and `shopsmart` with the values in your configuration. Query-result caching may apply to eligible repeated queries, but do not assume every rerun will use cached results.

## What to look for

Compare the filtered query with the full scan using the estimate/job details, not just how quickly the query finishes. Open `daily_sales` in the Explorer after creating it. The view and metadata query are also useful examples of how SQL helps us inspect and prepare data before modeling.
