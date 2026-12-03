# 03 — Predict customer churn

## Business question

Which customers might stop ordering, based on the information available before a chosen cutoff date? A business could use a reviewed risk list to decide whom to contact with a retention offer.

## What `churn.sql` does

Run the statements in order:

1. **Build features and a label.** Before the cutoff (2025-10-02), calculate each customer's recency, order frequency, and spend; add country, signup channel, support tickets, and tenure. Then check for an order after the cutoff to create the `churned` label.
2. **Check class balance.** Count customers in each label class before interpreting model metrics.
3. **Train a classifier.** Create a `BOOSTED_TREE_CLASSIFIER` model with `churned` as the label and `AUTO_SPLIT` for training/evaluation. `customer_id` is excluded as an input feature.
4. **Evaluate and explain.** `ML.EVALUATE` reports classification metrics; `ML.GLOBAL_EXPLAIN` shows which features influenced the model overall.
5. **Inspect predictions.** `ML.PREDICT` returns churn probabilities and the query ranks the top 20 customers.

The cutoff is the important modeling idea: features come from before the prediction point, while the label comes from after it. Using future information as a feature would leak the answer into training. The demo's definition of churn—no order in the observed future window—is only an example; a business must define churn for its own context.

## Run it

From the `demo/` directory, after sourcing `00_setup/config.sh`:

```bash
bash run_sql.sh 03_churn_classification/churn.sql
```

Model training can take several minutes. For a live session, pre-run the model and keep the query results available. You can also run each statement individually in BigQuery Studio.

## How to interpret the results

- Use the class counts to understand whether the labels are balanced.
- Read precision and recall in terms of the business action. A high score alone does not determine whether a campaign is worthwhile.
- Treat global feature importance as model behavior, not proof of cause and effect.
- The synthetic generator is designed to create patterns, so metrics and feature importance are illustrative and vary between runs.
- The final query applies the model to the demo feature table, including rows used in model development. It is an illustration of scoring SQL, not an independent estimate of real-world campaign performance. Production scoring should use current, eligible customer features and be evaluated on appropriate holdout data.

**Teaching point:** A useful classification demo starts with a clear label and leakage-safe features; `CREATE MODEL` is only one part of the work.
