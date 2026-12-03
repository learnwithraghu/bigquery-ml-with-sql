-- Generate synthetic ShopSmart data using only SQL.

-- Products (200)
CREATE OR REPLACE TABLE `${PROJECT_ID}.${DATASET}.products` AS
SELECT
  id AS product_id,
  CONCAT('Product ', id) AS product_name,
  ['Electronics','Home','Fashion','Sports','Books'][OFFSET(MOD(id, 5))] AS category,
  ROUND(5 + RAND() * 295, 2) AS price
FROM UNNEST(GENERATE_ARRAY(1, 200)) AS id;

-- Customers (10,000)
CREATE OR REPLACE TABLE `${PROJECT_ID}.${DATASET}.customers` AS
SELECT
  id AS customer_id,
  ['US','UK','DE','IN','BR'][OFFSET(CAST(FLOOR(RAND() * 5) AS INT64))] AS country,
  ['web','mobile','store'][OFFSET(CAST(FLOOR(RAND() * 3) AS INT64))] AS signup_channel,
  DATE_SUB(DATE '2025-12-31', INTERVAL CAST(FLOOR(RAND() * 900) + 60 AS INT64) DAY) AS signup_date,
  CAST(FLOOR(RAND() * 6) AS INT64) AS support_tickets,
  -- hidden propensity: higher means more active customer
  RAND() AS activity
FROM UNNEST(GENERATE_ARRAY(1, 10000)) AS id;

-- Orders (~60k), partitioned by day and clustered by customer
CREATE OR REPLACE TABLE `${PROJECT_ID}.${DATASET}.orders`
PARTITION BY order_date
CLUSTER BY customer_id AS
WITH raw AS (
  SELECT
    c.customer_id,
    c.activity,
    DATE_ADD(DATE '2024-01-01', INTERVAL d DAY) AS order_date,
    p.product_id,
    p.price,
    -- Weekly seasonality, yearly trend, and a November peak
    (1 + 0.3 * IF(EXTRACT(DAYOFWEEK FROM DATE_ADD(DATE '2024-01-01', INTERVAL d DAY)) IN (1, 7), 1, 0)
       + IF(EXTRACT(MONTH FROM DATE_ADD(DATE '2024-01-01', INTERVAL d DAY)) = 11, 0.5, 0)) AS season,
    d
  FROM `${PROJECT_ID}.${DATASET}.customers` c
  CROSS JOIN UNNEST(GENERATE_ARRAY(0, 729)) AS d
  JOIN `${PROJECT_ID}.${DATASET}.products` p
    ON p.product_id = 1 + MOD(c.customer_id * 7 + d, 200)
  WHERE
    -- active customers order often; low-activity customers stop ordering after day 500 (churners)
    RAND() < 0.0012 * c.activity * 2 * (1 + 0.3 * IF(EXTRACT(MONTH FROM DATE_ADD(DATE '2024-01-01', INTERVAL d DAY)) = 11, 1, 0))
    AND NOT (c.activity < 0.35 AND d > 500)
)
SELECT
  ROW_NUMBER() OVER () AS order_id,
  customer_id,
  order_date,
  product_id,
  CAST(1 + FLOOR(RAND() * 3) AS INT64) AS quantity,
  ROUND(price * (1 - 0.1 * RAND()), 2) AS unit_price
FROM raw;

-- Reviews (sample of orders) with free text for the generative AI demo
CREATE OR REPLACE TABLE `${PROJECT_ID}.${DATASET}.reviews` AS
WITH s AS (
  SELECT order_id, customer_id, product_id, CAST(1 + FLOOR(RAND() * 5) AS INT64) AS rating
  FROM `${PROJECT_ID}.${DATASET}.orders`
  WHERE RAND() < 0.01
)
SELECT
  order_id AS review_id, customer_id, product_id, rating,
  CASE
    WHEN rating >= 4 THEN ['Great quality, arrived quickly, would buy again!',
                           'Love it. Exactly as described and good value.',
                           'Fantastic product, my family loves it.'][OFFSET(MOD(order_id, 3))]
    WHEN rating = 3 THEN ['It is okay. Does the job but nothing special.',
                          'Average quality, delivery was a bit slow.',
                          'Decent for the price, packaging could be better.'][OFFSET(MOD(order_id, 3))]
    ELSE ['Broke after two days and support was unhelpful.',
          'Terrible. Not as described and the refund took weeks.',
          'Very disappointed, arrived damaged and late.'][OFFSET(MOD(order_id, 3))]
  END AS review_text
FROM s;

SELECT 'customers' AS tbl, COUNT(*) AS row_count FROM `${PROJECT_ID}.${DATASET}.customers`
UNION ALL SELECT 'products', COUNT(*) FROM `${PROJECT_ID}.${DATASET}.products`
UNION ALL SELECT 'orders', COUNT(*) FROM `${PROJECT_ID}.${DATASET}.orders`
UNION ALL SELECT 'reviews', COUNT(*) FROM `${PROJECT_ID}.${DATASET}.reviews`;
