-- Use case: forecast daily revenue for inventory and staffing planning.

-- 1. Train ARIMA_PLUS on daily revenue (auto-detects seasonality, trend, holidays, outliers)
CREATE OR REPLACE MODEL `${PROJECT_ID}.${DATASET}.sales_forecast_model`
OPTIONS (
  model_type = 'ARIMA_PLUS',
  time_series_timestamp_col = 'order_date',
  time_series_data_col = 'revenue',
  holiday_region = 'US',
  auto_arima = TRUE
) AS
SELECT order_date, revenue
FROM `${PROJECT_ID}.${DATASET}.daily_sales`;   -- view created in 02_bigquery_features

-- 2. Forecast next 30 days with 90% prediction interval
SELECT forecast_timestamp, ROUND(forecast_value) AS forecast, ROUND(prediction_interval_lower_bound) AS lower,
       ROUND(prediction_interval_upper_bound) AS upper
FROM ML.FORECAST(MODEL `${PROJECT_ID}.${DATASET}.sales_forecast_model`,
                 STRUCT(30 AS horizon, 0.9 AS confidence_level));

-- 3. Which patterns were learned? (weekly seasonality, trend, holidays)
SELECT time_series_timestamp, time_series_type, ROUND(time_series_data, 1) AS value, ROUND(weekly_seasonality, 1) AS weekly
FROM ML.EXPLAIN_FORECAST(MODEL `${PROJECT_ID}.${DATASET}.sales_forecast_model`, STRUCT(14 AS horizon))
ORDER BY time_series_timestamp DESC
LIMIT 20;

-- 4. Anomaly detection on history
SELECT time_series_timestamp AS order_date, ROUND(time_series_data) AS revenue, is_anomaly
FROM ML.DETECT_ANOMALIES(MODEL `${PROJECT_ID}.${DATASET}.sales_forecast_model`, STRUCT(0.99 AS anomaly_prob_threshold))
WHERE is_anomaly
ORDER BY time_series_timestamp;

-- 5. Model quality
SELECT * FROM ML.ARIMA_EVALUATE(MODEL `${PROJECT_ID}.${DATASET}.sales_forecast_model`);
