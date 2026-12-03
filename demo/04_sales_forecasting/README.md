# 04 — Forecast daily sales

## Business question

What might ShopSmart's daily revenue look like over the next 30 days? A demand-planning team could use a forecast as one input to inventory or staffing decisions.

## Prerequisite

Run `02_bigquery_features/features.sql` first. It creates the `daily_sales` view that this demo uses.

## What `forecast.sql` does

1. Trains an `ARIMA_PLUS` model from the daily revenue series, identifying `order_date` as the timestamp and `revenue` as the value. The options enable automatic ARIMA selection and specify the US holiday region.
2. Uses `ML.FORECAST` to request a 30-day horizon and 90% prediction interval.
3. Uses `ML.EXPLAIN_FORECAST` to inspect forecast components.
4. Uses `ML.DETECT_ANOMALIES` to flag historical observations under the configured anomaly threshold.
5. Uses `ML.ARIMA_EVALUATE` to inspect model evaluation information.

## Run it

From the `demo/` directory, after sourcing `00_setup/config.sh` and creating `daily_sales`:

```bash
bash run_sql.sh 04_sales_forecasting/forecast.sql
```

Training may take longer than a live demo slot, so consider pre-running the model. The output can also be inspected in BigQuery Studio's model evaluation view.

## What to look for

Look at the forecast value alongside its lower and upper prediction bounds. The interval represents uncertainty, not a guarantee. Review the forecast components and anomaly output as model-generated signals that need context. Because the data is synthetic, the forecast is not a real sales plan; in a real project, compare it with a time-based holdout and a simple baseline.
