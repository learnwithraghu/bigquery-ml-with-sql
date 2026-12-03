# 07 – Generative AI in SQL (~5 min)

**Use case:** analyse thousands of reviews for sentiment, topics and product-team summaries.

1. `bash setup_connection.sh` (do this before the session).
2. Run `genai.sql`; wait ~1 min after granting IAM if you see permission errors.
3. Note: Gemini model names and the response format change over time. If `gemini-2.0-flash` is unavailable, use a current model from the Vertex AI docs.
   With `flatten_json_output = TRUE` the generated text is in `ml_generate_text_llm_result`.
4. Costs are per token via Vertex AI; the demo uses ~10 short rows.
