# 03 – Churn prediction (~8 min)

**Use case:** find customers likely to leave so marketing can target them with offers.

Run `churn.sql` in order. Highlights:
- Features built with plain SQL; label is "no orders after the cutoff".
- One `CREATE MODEL` statement trains a boosted tree (takes a few minutes; pre-train as a backup).
- Show the model in the console: Evaluation, Schema, and Training tabs.
- `ML.GLOBAL_EXPLAIN` shows which features matter (expect recency to lead).

Note: data is synthetic, so metrics illustrate the workflow rather than real-world performance.
