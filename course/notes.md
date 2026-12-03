# BigQuery ML for Beginners – 1 Hour Course Notes

**Audience:** analysts, data engineers, and developers who know basic SQL but not ML.
**Goal:** show that you can build, evaluate, and use ML models with only SQL, inside BigQuery.
**Format:** ~35 min slides/talk + ~25 min live demo (the demo is in `/demo`, presented by the instructor only).

## Agenda (60 min)

| Part | Topic | Time |
|------|-------|------|
| 1 | Welcome & why BigQuery ML | 5 min |
| 2 | BigQuery in 10 minutes | 8 min |
| 3 | BigQuery ML concepts & model types | 8 min |
| 4 | Demo A – Data & BigQuery features | 7 min |
| 5 | Demo B – Classification: churn prediction | 8 min |
| 6 | Demo C – Forecasting & segmentation | 8 min |
| 7 | Demo D – Recommendations & generative AI in SQL | 8 min |
| 8 | Costs, best practices, wrap-up | 8 min |

(Demo parts are interleaved with theory in the timings; adjust to taste.)

---

## Part 1 – Welcome & why BigQuery ML (5 min)

- Traditional ML workflow: export data -> Python notebook -> train -> deploy -> move predictions back. Slow, many tools, data copies.
- BigQuery ML: **train, evaluate and predict where the data already lives, using SQL.**
- Who benefits: analysts (no Python needed), engineers (less plumbing), orgs (governance, no data movement).
- What we will build today with ShopSmart (fictional online store):
  1. Predict which customers will churn
  2. Forecast daily sales
  3. Segment customers
  4. Recommend products
  5. Use generative AI from SQL to analyse reviews

## Part 2 – BigQuery in 10 minutes (8 min)

- Serverless, petabyte-scale data warehouse; no clusters to manage.
- Storage and compute are separated; pay for bytes processed (on-demand) or slots (editions).
- Hierarchy: **Project -> Dataset -> Table / View / Model**. Models are first-class objects in a dataset.
- Loading data: console upload, `bq load`, `LOAD DATA` SQL, streaming, Cloud Storage external tables.
- Handy features to mention: partitioning & clustering, `INFORMATION_SCHEMA`, query cache, dry-run cost estimate, `GENERATE_ARRAY`/`RAND` for synthetic data, window functions, `STRUCT`/`ARRAY`.
- Tip: show the bytes-processed estimate in the console before running a query.

## Part 3 – BigQuery ML concepts (8 min)

Core workflow of four statements:

| Step | SQL |
|------|-----|
| Train | `CREATE MODEL ... OPTIONS(model_type=...) AS SELECT ...` |
| Evaluate | `ML.EVALUATE(MODEL ...)` |
| Predict | `ML.PREDICT(MODEL ..., TABLE/SELECT ...)` |
| Explain | `ML.EXPLAIN_PREDICT`, `ML.GLOBAL_EXPLAIN`, `ML.FEATURE_IMPORTANCE`, `ML.WEIGHTS` |

Built-in model types we touch on:

| Problem | `model_type` | Demo |
|---------|--------------|------|
| Classification | `LOGISTIC_REG`, `BOOSTED_TREE_CLASSIFIER`, `RANDOM_FOREST_CLASSIFIER` | Churn |
| Regression | `LINEAR_REG`, `BOOSTED_TREE_REGRESSOR` | (mention) |
| Time-series forecasting | `ARIMA_PLUS` | Daily sales |
| Clustering | `KMEANS` | Segmentation |
| Recommendation | `MATRIX_FACTORIZATION` | Products |
| Deep learning / imported | `DNN_CLASSIFIER`, `TENSORFLOW` import | (mention) |
| Generative AI / remote models | `REMOTE` models over Vertex AI (Gemini), `AI.GENERATE`, `ML.GENERATE_TEXT` | Review analysis |

Key ideas for beginners:
- **Label** = what you predict; **features** = inputs.
- Training/eval split is automatic by default (`data_split_method`); can be customised.
- Preprocessing such as scaling and one-hot encoding is done automatically; `TRANSFORM` clause keeps it consistent at prediction time.
- Evaluate with the right metric: precision/recall/ROC AUC (classification), MAE/RMSE/R² (regression), Davies-Bouldin (clustering), AIC (ARIMA).

## Part 4 – Demo A: Dataset & BigQuery features (7 min)

Folders: `demo/00_setup`, `demo/01_data`, `demo/02_bigquery_features`.

- Create the dataset with `bq`/SQL; show it in the console.
- Generate synthetic tables with SQL (customers, products, orders, reviews) and load a small CSV with `bq load`.
- Show: partitioned & clustered table, a view, `INFORMATION_SCHEMA`, dry-run cost, query cache.
- Talking point: "We created 10k customers and ~60k orders without leaving SQL."

## Part 5 – Demo B: Churn classification (8 min)

Folder: `demo/03_churn_classification`.

- Business question: which customers are likely to stop buying in the next 90 days?
- Build features per customer (recency, frequency, monetary value, support tickets).
- `CREATE MODEL` with `BOOSTED_TREE_CLASSIFIER` (and show `LOGISTIC_REG` as the simple baseline).
- `ML.EVALUATE`, `ML.ROC_CURVE`, `ML.GLOBAL_EXPLAIN` -> "what drives churn?"
- `ML.PREDICT` -> list top at-risk customers for a retention campaign.

## Part 6 – Demo C: Forecasting & segmentation (8 min)

Folders: `demo/04_sales_forecasting`, `demo/05_customer_segmentation`.

- `ARIMA_PLUS`: forecast 30 days of sales with holidays/seasonality; `ML.FORECAST`, `ML.EXPLAIN_FORECAST`, `ML.DETECT_ANOMALIES`.
- `KMEANS`: group customers into segments with no labels; `ML.PREDICT`/`ML.CENTROIDS` to name the segments (VIP, bargain hunters, etc.).

## Part 7 – Demo D: Recommendations & generative AI (8 min)

Folders: `demo/06_recommendations`, `demo/07_generative_ai`.

- `MATRIX_FACTORIZATION` (implicit feedback) -> `ML.RECOMMEND` "customers also like".
- Generative AI from SQL: create a connection + remote Gemini model, then use `AI.GENERATE` / `ML.GENERATE_TEXT` for sentiment, topic extraction and summarisation of reviews. Show built-in `ML.UNDERSTAND_TEXT`/`AI.*` options exist too.
- Note: this part needs a Cloud resource connection and Vertex AI API; set up beforehand (script in the demo).

## Part 8 – Costs, best practices, wrap-up (8 min)

- Cost: `CREATE MODEL` is billed on bytes processed (on-demand) for most built-in models; some (e.g. boosted trees, ARIMA, remote models) have different pricing – check the pricing page. Use small samples when learning; use the free tier (1 TB queries/month).
- Best practices: select only needed columns; use `TRANSFORM`; hold out evaluation data by time for forecasting/churn; monitor with `ML.EVALUATE` over new data; keep feature SQL in views.
- Limits: not every algorithm exists in BQML -> use Vertex AI integration / model import for custom models.
- Cleanup: run `demo/08_cleanup`.
- Next steps: official docs "Introduction to BigQuery ML", Google Cloud Skills Boost labs, try your own data.
- Recap slide: **Data -> CREATE MODEL -> ML.EVALUATE -> ML.PREDICT. All in SQL.**

---

## Instructor checklist

- [ ] Project with billing, BigQuery + Vertex AI + BigQuery Connection APIs enabled
- [ ] `gcloud auth login` and `gcloud config set project <PROJECT_ID>`
- [ ] Run `demo/00_setup` and `demo/01_data` ahead of time (5 min)
- [ ] Pre-train the slower models (`03`, `04`) as backup so you can show results if time is short
- [ ] Open console tabs: BigQuery Studio, the dataset, Job history
- [ ] Run `demo/08_cleanup` after the session to avoid charges
