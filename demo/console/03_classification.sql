-- Replace YOUR_PROJECT_ID and run the numbered statements in order.
-- The first statement replaces any existing model with this name.

-- 1. Classify customers by the future 90-day churn label.
CREATE OR REPLACE MODEL `YOUR_PROJECT_ID.shopsmart.churn_model`
OPTIONS (
  model_type = 'LOGISTIC_REG',
  input_label_cols = ['churned'],
  data_split_method = 'CUSTOM',
  data_split_col = 'is_eval'
) AS
SELECT recency_days, frequency, monetary, churned,
  MOD(customer_id, 5) = 0 AS is_eval
FROM `YOUR_PROJECT_ID.shopsmart.customer_snapshots`;

-- 2. Evaluate on the rows reserved by the custom split.
SELECT * FROM ML.EVALUATE(MODEL `YOUR_PROJECT_ID.shopsmart.churn_model`);

-- 3. Rank example customers by their predicted probability of churn.
-- These rows were used for model development, not as independent evidence.
SELECT customer_id, predicted_churned,
  ROUND(p.prob, 3) AS churn_probability,
  recency_days, frequency, monetary
FROM ML.PREDICT(
  MODEL `YOUR_PROJECT_ID.shopsmart.churn_model`,
  (SELECT customer_id, recency_days, frequency, monetary
   FROM `YOUR_PROJECT_ID.shopsmart.customer_snapshots`)
), UNNEST(predicted_churned_probs) AS p
WHERE CAST(p.label AS STRING) = '1'
ORDER BY churn_probability DESC, customer_id
LIMIT 20;
