-- Run statements one at a time in BigQuery Studio.

-- 1. Partition pruning: only scans a month of data (compare bytes processed with the next query)
SELECT COUNT(*) FROM `${PROJECT_ID}.${DATASET}.orders`
WHERE order_date BETWEEN '2025-06-01' AND '2025-06-30';

SELECT COUNT(*) FROM `${PROJECT_ID}.${DATASET}.orders`;

-- 2. A reusable view
CREATE OR REPLACE VIEW `${PROJECT_ID}.${DATASET}.daily_sales` AS
SELECT order_date, SUM(quantity * unit_price) AS revenue, COUNT(*) AS orders
FROM `${PROJECT_ID}.${DATASET}.orders`
GROUP BY order_date;

-- 3. Window functions: 7-day moving average
SELECT order_date, revenue,
  AVG(revenue) OVER (ORDER BY order_date ROWS BETWEEN 6 PRECEDING AND CURRENT ROW) AS revenue_7d_avg
FROM `${PROJECT_ID}.${DATASET}.daily_sales`
ORDER BY order_date DESC
LIMIT 14;

-- 4. Metadata with INFORMATION_SCHEMA
SELECT table_name, total_rows, ROUND(total_logical_bytes / POW(1024, 2), 1) AS size_mb
FROM `${PROJECT_ID}.${DATASET}.INFORMATION_SCHEMA.TABLE_STORAGE`
ORDER BY total_logical_bytes DESC;

-- 5. Top categories by revenue (join + aggregation)
SELECT p.category, ROUND(SUM(o.quantity * o.unit_price)) AS revenue
FROM `${PROJECT_ID}.${DATASET}.orders` o
JOIN `${PROJECT_ID}.${DATASET}.products` p USING (product_id)
GROUP BY p.category
ORDER BY revenue DESC;
