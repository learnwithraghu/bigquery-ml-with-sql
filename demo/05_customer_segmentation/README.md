# 05 — Group customers into segments

## Business question

Can we find groups of customers with similar purchasing patterns, even though no segment labels exist in the data? A marketing team could use well-understood groups to tailor analysis or campaigns.

## What `segments.sql` does

1. Creates one RFM-style row per customer:
   - **Recency:** days since the most recent order.
   - **Frequency:** number of orders.
   - **Monetary:** total order spend.
2. Trains a `KMEANS` model with four clusters and standardized features. `customer_id` is excluded from the clustering inputs.
3. Runs model evaluation and assigns customers to centroid IDs with `ML.PREDICT`.
4. Summarizes the average recency, frequency, and spend for each centroid.

## Run it

From the `demo/` directory, after sourcing `00_setup/config.sh` and creating the orders table:

```bash
bash run_sql.sh 05_customer_segmentation/segments.sql
```

## What to look for

Compare the profile statistics for each centroid and ask learners what patterns they notice. The model returns cluster IDs, not business meanings. A human may describe a group as “frequent, high-spend customers” only if its profile supports that interpretation.

The choice of four clusters is a demonstration setting, not proof that four is the best number. In a real analysis, compare alternatives and check whether the resulting groups are stable, useful, and appropriate for the intended action.

**Teaching point:** Clustering is unsupervised: there is no label column, and interpreting the groups is part of the analysis.
