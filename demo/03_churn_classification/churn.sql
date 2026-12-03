-- Use case: predict customers who will not order in the final 90 days.
-- Features come from history BEFORE the cutoff; label from the 90 days AFTER (avoids leakage).

-- 1. Feature table
CREATE OR REPLACE TABLE `${PROJECT_ID}.${DATASET}.churn_features` AS
WITH cutoff AS (SELECT DATE '2025-10-02' AS d),
hist AS (
  SELECT o.customer_id,
    DATE_DIFF((SELECT d FROM cutoff), MAX(o.order_date), DAY) AS recency_days,
    COUNT(*) AS frequency,
    SUM(o.quantity * o.unit_price) AS monetary
  FROM `${PROJECT_ID}.${DATASET}.orders` o, cutoff
  WHERE o.order_date < cutoff.d
  GROUP BY o.customer_id
),
future AS (
  SELECT DISTINCT o.customer_id
  FROM `${PROJECT_ID}.${DATASET}.orders` o, cutoff
  WHERE o.order_date >= cutoff.d
)
SELECT
  h.customer_id, h.recency_days, h.frequency, h.monetary,
  c.country, c.signup_channel, c.support_tickets,
  DATE_DIFF((SELECT d FROM cutoff), c.signup_date, DAY) AS tenure_days,
  IF(f.customer_id IS NULL, 1, 0) AS churned
FROM hist h
JOIN `${PROJECT_ID}.${DATASET}.customers` c USING (customer_id)
LEFT JOIN future f USING (customer_id);

-- 2. Class balance
SELECT churned, COUNT(*) AS customers FROM `${PROJECT_ID}.${DATASET}.churn_features` GROUP BY churned;

-- 3. Train (customer_id excluded from features)
CREATE OR REPLACE MODEL `${PROJECT_ID}.${DATASET}.churn_model`
OPTIONS (
  model_type = 'BOOSTED_TREE_CLASSIFIER',
  input_label_cols = ['churned'],
  data_split_method = 'AUTO_SPLIT',
  enable_global_explain = TRUE,
  max_iterations = 30
) AS
SELECT * EXCEPT (customer_id) FROM `${PROJECT_ID}.${DATASET}.churn_features`;

-- 4. Evaluate: precision, recall, accuracy, f1, log_loss, roc_auc
SELECT * FROM ML.EVALUATE(MODEL `${PROJECT_ID}.${DATASET}.churn_model`);

-- 5. What drives churn?
SELECT * FROM ML.GLOBAL_EXPLAIN(MODEL `${PROJECT_ID}.${DATASET}.churn_model`) ORDER BY attribution DESC;

-- 6. Predict: top 20 at-risk customers for the retention campaign
SELECT
  customer_id,
  ROUND(p.prob, 3) AS churn_probability,
  recency_days, frequency, monetary
FROM ML.PREDICT(MODEL `${PROJECT_ID}.${DATASET}.churn_model`,
                (SELECT * FROM `${PROJECT_ID}.${DATASET}.churn_features`)),
     UNNEST(predicted_churned_probs) AS p
WHERE p.label = 1
ORDER BY p.prob DESC
LIMIT 20;

-- 7. (Optional) Simple baseline for comparison:
-- CREATE OR REPLACE MODEL `${PROJECT_ID}.${DATASET}.churn_logreg`
-- OPTIONS (model_type = 'LOGISTIC_REG', input_label_cols = ['churned'])
-- AS SELECT * EXCEPT (customer_id) FROM `${PROJECT_ID}.${DATASET}.churn_features`;
