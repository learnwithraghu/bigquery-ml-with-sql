-- Use case: marketing segments without labels (RFM + KMEANS).

CREATE OR REPLACE TABLE `${PROJECT_ID}.${DATASET}.customer_rfm` AS
SELECT customer_id,
  DATE_DIFF(DATE '2025-12-31', MAX(order_date), DAY) AS recency_days,
  COUNT(*) AS frequency,
  SUM(quantity * unit_price) AS monetary
FROM `${PROJECT_ID}.${DATASET}.orders`
GROUP BY customer_id;

CREATE OR REPLACE MODEL `${PROJECT_ID}.${DATASET}.customer_segments`
OPTIONS (model_type = 'KMEANS', num_clusters = 4, standardize_features = TRUE) AS
SELECT * EXCEPT (customer_id) FROM `${PROJECT_ID}.${DATASET}.customer_rfm`;

-- Quality (lower Davies-Bouldin index is better)
SELECT * FROM ML.EVALUATE(MODEL `${PROJECT_ID}.${DATASET}.customer_segments`);

-- Segment profiles: use averages to name the segments (VIP, loyal, at-risk, dormant...)
SELECT centroid_id, COUNT(*) AS customers,
  ROUND(AVG(recency_days)) AS avg_recency, ROUND(AVG(frequency), 1) AS avg_frequency, ROUND(AVG(monetary)) AS avg_spend
FROM ML.PREDICT(MODEL `${PROJECT_ID}.${DATASET}.customer_segments`,
                (SELECT * FROM `${PROJECT_ID}.${DATASET}.customer_rfm`))
GROUP BY centroid_id
ORDER BY avg_spend DESC;
