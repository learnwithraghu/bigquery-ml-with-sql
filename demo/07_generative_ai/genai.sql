-- Use case: understand customer reviews at scale with Gemini, straight from SQL.
-- Requires setup_connection.sh to have been run. Connection location must match the dataset location.

-- 1. Remote model pointing at Gemini in Vertex AI
CREATE OR REPLACE MODEL `${PROJECT_ID}.${DATASET}.gemini_model`
REMOTE WITH CONNECTION `${PROJECT_ID}.${LOCATION}.${CONNECTION}`
OPTIONS (ENDPOINT = 'gemini-2.0-flash');

-- 2. Sentiment + topic extraction for 10 reviews
SELECT review_id, rating, review_text,
       ml_generate_text_llm_result AS analysis
FROM ML.GENERATE_TEXT(
  MODEL `${PROJECT_ID}.${DATASET}.gemini_model`,
  (
    SELECT review_id, rating, review_text,
      CONCAT('Classify the sentiment (positive/neutral/negative) and give the main topic in 3 words. Review: ', review_text) AS prompt
    FROM `${PROJECT_ID}.${DATASET}.reviews`
    LIMIT 10
  ),
  STRUCT(0.1 AS temperature, 100 AS max_output_tokens, TRUE AS flatten_json_output)
);

-- 3. Summarise all low-rated reviews into an action list for the product team
WITH bad AS (
  SELECT STRING_AGG(DISTINCT review_text, '\n') AS reviews
  FROM `${PROJECT_ID}.${DATASET}.reviews` WHERE rating <= 2
)
SELECT ml_generate_text_llm_result AS summary
FROM ML.GENERATE_TEXT(
  MODEL `${PROJECT_ID}.${DATASET}.gemini_model`,
  (SELECT CONCAT('Summarise the key complaints in 3 bullet points and suggest 3 fixes:\n', reviews) AS prompt FROM bad),
  STRUCT(0.2 AS temperature, 300 AS max_output_tokens, TRUE AS flatten_json_output)
);

-- 4. Newer shortcut (if available in your project): AI.GENERATE needs no CREATE MODEL
-- SELECT review_text, AI.GENERATE(CONCAT('One-word sentiment: ', review_text),
--        connection_id => '${PROJECT_ID}.${LOCATION}.${CONNECTION}', endpoint => 'gemini-2.0-flash').result AS sentiment
-- FROM `${PROJECT_ID}.${DATASET}.reviews` LIMIT 5;
