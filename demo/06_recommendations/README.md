# 06 — Recommend products from purchase behavior

## Business question

Given a customer's past purchases, which other products might be relevant to recommend in an app or email?

## What `recommend.sql` does

1. Aggregates order quantities for each customer-product pair. These counts are **implicit feedback**: a purchase indicates an interaction, but it is not an explicit customer rating.
2. Trains a `MATRIX_FACTORIZATION` model using customer, product, and purchase-count columns.
3. Evaluates the model and calls `ML.RECOMMEND` for a few example customers.
4. Ranks the results and returns up to five recommended products per customer.

## Run it

From the `demo/` directory, after sourcing `00_setup/config.sh` and creating the orders and customers tables:

```bash
bash run_sql.sh 06_recommendations/recommend.sql
```

Training can take several minutes. Some billing configurations may require reserved capacity for matrix-factorization training; check current BigQuery ML requirements before the session and pre-run the model if needed.

## What to look for

The result contains a customer, a product, and a recommendation confidence score. Treat that score as a model-ranking signal, not a probability that the customer will buy. Consider how a production system would exclude products already purchased, evaluate recommendations on held-out interactions, and account for relevance and diversity.

**Teaching point:** Recommendation models can learn from interaction patterns even when users have not supplied explicit ratings.
