-- Use case: "Recommended for you" using implicit feedback (purchase counts).

-- Matrix factorization with implicit feedback may need reserved slots on some billing setups;
-- if training fails with a reservation error, see the BigQuery ML docs for MATRIX_FACTORIZATION.

CREATE OR REPLACE TABLE `${PROJECT_ID}.${DATASET}.purchase_matrix` AS
SELECT customer_id, product_id, SUM(quantity) AS purchases
FROM `${PROJECT_ID}.${DATASET}.orders`
GROUP BY customer_id, product_id;

CREATE OR REPLACE MODEL `${PROJECT_ID}.${DATASET}.product_recommender`
OPTIONS (
  model_type = 'MATRIX_FACTORIZATION',
  feedback_type = 'IMPLICIT',
  user_col = 'customer_id',
  item_col = 'product_id',
  rating_col = 'purchases',
  l2_reg = 30,
  num_factors = 16
) AS
SELECT customer_id, product_id, purchases FROM `${PROJECT_ID}.${DATASET}.purchase_matrix`;

SELECT * FROM ML.EVALUATE(MODEL `${PROJECT_ID}.${DATASET}.product_recommender`);

-- Top 5 recommendations for a few customers
SELECT customer_id, product_id, ROUND(predicted_purchases_confidence, 3) AS score
FROM ML.RECOMMEND(MODEL `${PROJECT_ID}.${DATASET}.product_recommender`,
                  (SELECT customer_id FROM `${PROJECT_ID}.${DATASET}.customers` WHERE customer_id IN (1, 2, 3)))
QUALIFY ROW_NUMBER() OVER (PARTITION BY customer_id ORDER BY predicted_purchases_confidence DESC) <= 5
ORDER BY customer_id, score DESC;
