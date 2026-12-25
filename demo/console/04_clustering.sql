-- Replace YOUR_PROJECT_ID and run the numbered statements in order.
-- The first statement replaces any existing model with this name.

-- 1. Find three groups using only features available at the snapshot date.
CREATE OR REPLACE MODEL `YOUR_PROJECT_ID.shopsmart.customer_segments`
OPTIONS (
  model_type = 'KMEANS',
  num_clusters = 3,
  standardize_features = TRUE
) AS
SELECT recency_days, frequency, monetary
FROM `YOUR_PROJECT_ID.shopsmart.customer_snapshots`;

-- 2. Inspect clustering metrics.
SELECT * FROM ML.EVALUATE(MODEL `YOUR_PROJECT_ID.shopsmart.customer_segments`);

-- 3. Assign customers to clusters and profile their original-scale features.
SELECT centroid_id, COUNT(*) AS customers,
  ROUND(AVG(recency_days), 1) AS avg_recency_days,
  ROUND(AVG(frequency), 1) AS avg_frequency,
  ROUND(AVG(monetary), 2) AS avg_monetary
FROM ML.PREDICT(
  MODEL `YOUR_PROJECT_ID.shopsmart.customer_segments`,
  (SELECT customer_id, recency_days, frequency, monetary
   FROM `YOUR_PROJECT_ID.shopsmart.customer_snapshots`)
)
GROUP BY centroid_id
ORDER BY centroid_id;
