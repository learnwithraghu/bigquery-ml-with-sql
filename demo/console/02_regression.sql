-- Replace YOUR_PROJECT_ID and run the numbered statements in order.
-- The first statement replaces any existing model with this name.

-- 1. Predict customer spend in the 90 days after the snapshot.
CREATE OR REPLACE MODEL `YOUR_PROJECT_ID.shopsmart.spend_model`
OPTIONS (
  model_type = 'LINEAR_REG',
  input_label_cols = ['future_spend'],
  data_split_method = 'CUSTOM',
  data_split_col = 'is_eval'
) AS
SELECT recency_days, frequency, monetary, future_spend,
  MOD(customer_id, 5) = 0 AS is_eval
FROM `YOUR_PROJECT_ID.shopsmart.customer_snapshots`;

-- 2. Evaluate on the rows reserved by the custom split.
SELECT * FROM ML.EVALUATE(MODEL `YOUR_PROJECT_ID.shopsmart.spend_model`);

-- 3. Score example rows. These are not new or independent customers.
SELECT customer_id, ROUND(predicted_future_spend, 2) AS predicted_spend,
  recency_days, frequency, monetary
FROM ML.PREDICT(
  MODEL `YOUR_PROJECT_ID.shopsmart.spend_model`,
  (SELECT customer_id, recency_days, frequency, monetary
   FROM `YOUR_PROJECT_ID.shopsmart.customer_snapshots`)
)
ORDER BY customer_id
LIMIT 20;
