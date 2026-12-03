# 02 – BigQuery features tour (~3 min)

Run `features.sql` statement by statement in the console.

- Show the "bytes processed" estimate for the partitioned vs. full-scan query.
- Re-run a query to demonstrate the free query cache.
- CLI dry run: `bq query --use_legacy_sql=false --dry_run 'SELECT * FROM \`PROJECT.shopsmart.orders\`'`
- Console: Explorer -> `daily_sales` view, Job history, Schema tab.
