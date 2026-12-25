-- Replace YOUR_PROJECT_ID everywhere, then run each numbered statement.
-- The first statement fails if this table already exists.

-- 1. Create a table for historical customer snapshots and future outcomes.
CREATE TABLE `YOUR_PROJECT_ID.shopsmart.customer_snapshots` (
  customer_id INT64,
  recency_days INT64,
  frequency INT64,
  monetary NUMERIC,
  future_spend NUMERIC,
  churned INT64
);

-- 2. Insert 1,200 synthetic snapshots. Features are known at 2026-01-01;
-- labels describe the next 90 days, up to but not including 2026-04-01.
INSERT INTO `YOUR_PROJECT_ID.shopsmart.customer_snapshots`
  (customer_id, recency_days, frequency, monetary, future_spend, churned)
WITH features AS (
  SELECT
    customer_id,
    3 + MOD(customer_id * 17, 120) AS recency_days,
    1 + MOD(customer_id * 13, 25) AS frequency,
    CAST((1 + MOD(customer_id * 13, 25)) *
         (25 + MOD(customer_id * 19, 100)) AS NUMERIC) AS monetary
  FROM UNNEST(GENERATE_ARRAY(1, 1200)) AS customer_id
),
outcomes AS (
  SELECT *,
    IF(recency_days * 0.8 - frequency * 1.5 +
       MOD(customer_id * 31, 100) > 85, 1, 0) AS churned
  FROM features
)
SELECT customer_id, recency_days, frequency, monetary,
  IF(churned = 1, CAST(0 AS NUMERIC),
    ROUND(GREATEST(CAST(5 AS NUMERIC),
      monetary * (CAST(0.25 AS NUMERIC) + CAST(0.03 AS NUMERIC) *
        MOD(customer_id * 7, 15)) +
      frequency * 6 - recency_days * 2 + MOD(customer_id * 29, 81) - 40), 2)
  ) AS future_spend,
  churned
FROM outcomes;

-- 3. Check row count, distinct customers, class balance, and consistency.
SELECT
  COUNT(*) AS row_count,
  COUNT(DISTINCT customer_id) AS customers,
  COUNTIF(churned = 1) AS churned_customers,
  COUNTIF(churned = 0) AS returning_customers,
  COUNTIF((churned = 1 AND future_spend != 0) OR
          (churned = 0 AND future_spend <= 0)) AS inconsistent_outcomes
FROM `YOUR_PROJECT_ID.shopsmart.customer_snapshots`;

-- 4. Inspect the first ten examples.
SELECT * FROM `YOUR_PROJECT_ID.shopsmart.customer_snapshots`
ORDER BY customer_id
LIMIT 10;
