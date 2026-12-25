# BigQuery ML with SQL: instructor guide

## Session at a glance

**Audience:** Analysts, data engineers, developers, and other SQL users who are new to machine learning. Basic `SELECT`, filtering, aggregation, and the idea of a table are assumed; prior ML knowledge is not.

**Format:** A one-hour instructor-led session with BigQuery Console demonstrations. These are teaching notes and slide-building material, not a transcript. Choose your own wording and examples.

**Central message:** When data is in BigQuery, supported ML models can be trained, evaluated, and used with SQL in the same environment. SQL reduces tooling and data movement for suitable problems; it does not eliminate the need for good data, appropriate evaluation, or human judgment.

**Learning outcomes:** By the end, learners should be able to:

1. Explain the difference between regression, classification, and clustering.
2. Identify features, labels, a prediction point, and the risk of data leakage.
3. Recognize `CREATE MODEL`, `ML.EVALUATE`, and `ML.PREDICT` in a BigQuery SQL workflow.
4. Interpret example outputs and explain why a prediction or cluster is not automatically a business decision.
5. Describe basic setup, cost, privacy, and cleanup considerations.

**Scope:** One synthetic retail dataset and three model types: linear regression, logistic regression for binary classification, and K-means clustering. This is an introduction to ML with SQL, not a survey of all BigQuery ML capabilities or an attempt to prove production model quality.

## Instructor preparation

- Read the [console demo guide](../demo/console/README.md) and run its four SQL files in sequence before the session. Use a dedicated dataset in the intended project and location.
- Confirm billing, BigQuery job/dataset/table/model permissions, and your organization's data-location requirements. Dataset location is fixed when created. Check current [BigQuery](https://cloud.google.com/bigquery/pricing) and [BigQuery ML](https://cloud.google.com/bigquery-ml/pricing) pricing; training, queries, and storage can incur charges.
- Prepare tabs or saved queries for the data, regression, classification, and clustering statements. Run training beforehand and keep completed job results visible as a fallback. Model jobs may not finish during the live explanation.
- Show dataset creation and a sample `CREATE TABLE` and `INSERT` in the console. If using the already-prepared table, explain that the full insert was run once beforehand; rerunning it duplicates rows. The example uses no terminal, local runtime, CSV upload, or external connection.
- Explain that training SQL uses `CREATE OR REPLACE MODEL`, so rerunning it replaces the named model. Do not use shared or production resources for the demonstration.
- Expect synthetic patterns, not authoritative metrics. The data generator explicitly constructs outcomes from features; scores demonstrate mechanics, not real-world predictive power.

## Suggested teaching sequence

1. **Orient:** Introduce the business problem, BigQuery, and why SQL-based ML is useful.
2. **Prepare:** Create a dedicated dataset in the console; show table creation, data insertion, and a sample of the data.
3. **Model:** Explain the common ML workflow, then demonstrate regression, classification, and clustering in that order.
4. **Consolidate:** Compare the model outputs, discuss responsible interpretation and costs, and summarize the takeaways.

If time is tight, show saved training results rather than waiting; prioritize the three questions, the difference between labels and features, and what the SQL outputs mean. Keep the final discussion and cleanup guidance.

## 1. Why machine learning in BigQuery?

### The business context

ShopSmart is a fictional online store. Its team already analyzes customer activity with SQL and has three different questions:

| Business question | Problem type | Desired output |
|---|---|---|
| How much might a customer spend in the next 90 days? | Regression | A numeric estimate |
| Might a customer place no order in the next 90 days? | Binary classification | A class and probability |
| Which customers have similar purchasing patterns? | Clustering | A group assignment and group profile |

These are different questions about the same customers, not three interchangeable models. Start with the decision and the available data, then choose a suitable approach.

### BigQuery and BigQuery ML

BigQuery is Google Cloud's managed analytics platform. A project contains datasets, and a dataset can contain tables, views, and ML models. In BigQuery Studio, the Explorer shows these objects; the query editor submits SQL jobs and displays results and job details. Google manages the underlying infrastructure, although the user remains responsible for access, usage, data, and cost.

BigQuery ML lets users create and use supported models through SQL. The training data is returned by a `SELECT`; a trained model is stored as a dataset object. Later SQL refers to that model for evaluation or predictions. This can simplify a workflow when both the data and the desired model are supported in BigQuery, but a separate ML environment can still be appropriate for other requirements.

**Teaching prompt:** Ask learners what handoffs might be reduced if data preparation, training, and scoring happen in the same analytics environment. Follow up: which decisions would still require people? Examples include label definition, feature selection, validation, approval, and monitoring.

## 2. Dataset and example data

### Console setup

In BigQuery Studio, select the correct Google Cloud project, use the project's Explorer actions menu to create a dedicated `shopsmart` dataset, and choose an appropriate supported location. The [demo guide](../demo/console/README.md) contains the detailed permissions, console steps, identifier replacements, and cleanup instructions.

Open [`01_data.sql`](../demo/console/01_data.sql). Replace `YOUR_PROJECT_ID` in every statement with the actual project ID, retaining the backticks. Run the numbered statements in order: `CREATE TABLE`, `INSERT`, the checks, and the sample `SELECT`. The table creation deliberately fails if a table of that name already exists, and the insert is not idempotent.

### What a row represents

Each row represents one synthetic customer at the snapshot date, **2026-01-01**. The first three measurements represent historical purchasing behavior available at that point. The two outcomes describe the subsequent 90 days, from 2026-01-01 through 2026-03-31 inclusive.

| Column | Meaning | Role |
|---|---|---|
| `customer_id` | Identifier for the customer | Retained for joining and displaying results, not a model feature |
| `recency_days` | Days since the last purchase at the snapshot | Feature |
| `frequency` | Number of past purchases | Feature |
| `monetary` | Past purchase value | Feature |
| `future_spend` | Synthetic spend in the following 90 days | Regression label |
| `churned` | `1` for no purchase in that period, otherwise `0` | Classification label |

Recency, frequency, and monetary value are often called **RFM** features. They are simple summaries of customer activity, not universal definitions. In an actual dataset, explicitly define the observation window, currency, refunds, customer eligibility, and how missing or incomplete records are handled.

The script inserts 1,200 rows with deterministic formulas; it does not derive actual order histories. Churned customers have zero future spend and returning customers have positive spend by construction. Check that the summary returns 1,200 rows, 1,200 distinct customers, both classes, and zero inconsistent outcomes. Inspect a few rows. The exact numerical features and outcomes are fabricated, and the relationships are intentionally embedded in the generator.

**Teaching prompt:** Ask learners which columns would be known on the snapshot date. Then ask whether `future_spend` can be used to predict churn at that date. It cannot: it is a future outcome and would leak the answer.

## 3. Core ML concepts

### Features, labels, and examples

A **feature** is an input available when a prediction is made. A **label** is the known outcome that a supervised model learns to estimate from past examples. A training example pairs feature values with a label. Here the same RFM features support two supervised questions, but each question has a different label.

Training adjusts model parameters to fit examples. Prediction applies the trained model to feature values. Evaluation compares output with known outcomes not used for fitting. A model can fit training data and still perform poorly on new data: this is one form of **overfitting**.

**Leakage** occurs when a model uses information unavailable at the prediction point, or when evaluation lets information from training contaminate the assessment. Future spend and churn must not be used as input features. An identifier should not be used as a predictive feature merely because it exists in the table; it can encode accidental patterns without meaningful business information.

### Training and evaluation split

The two supervised scripts use `DATA_SPLIT_METHOD = 'CUSTOM'` and `MOD(customer_id, 5) = 0 AS is_eval`. BigQuery ML treats `TRUE` rows as evaluation rows and `FALSE` rows as training rows; it excludes the split column from features. With the provided unique IDs, 960 rows are used for training and 240 for evaluation. The identifier itself is excluded from training.

`ML.EVALUATE(MODEL ...)` without a separate input uses the evaluation data saved during training when available. Thus the displayed metrics are not calculated on the fitting rows. The later prediction examples score rows from the same development dataset, including training rows; their purpose is to show SQL output, not to estimate independent performance.

This deterministic ID split is convenient for teaching, not a universal validation strategy. Here IDs and synthetic values are generated by formulas, so the split can produce patterned or non-representative groups. Real applications should consider an untouched test set, leakage between related customers, class balance, drift, and time-based holdouts when predicting future behavior. A stronger evaluation uses data from later periods and labels unavailable to model developers during tuning.

### Common SQL workflow

1. Prepare one row per example with only features available at prediction time and, for supervised training, its known label.
2. Use `CREATE MODEL ... OPTIONS (...) AS SELECT ...` to select the model type, identify the label and split, and train from a query.
3. Run `ML.EVALUATE` and interpret metrics for the decision, checking an appropriate holdout.
4. Use `ML.PREDICT` with feature columns to generate results. Keep the identifier for joining results back, but do not train on it.
5. Review the output, operational risks, and behavior over time before any real action.

`CREATE OR REPLACE MODEL` overwrites an existing model of the same name. Model jobs, queries, and storage can be billable. A successfully created model is not necessarily a useful or safe model.

## 4. Regression: predict a number

### Concept and use case

**Regression** estimates a numeric target. ShopSmart wants to estimate a customer's spend during the next 90 days. The target is `future_spend`; features are `recency_days`, `frequency`, and `monetary`. The example trains a `LINEAR_REG` model, which models the relationship between inputs and the target with a linear combination of learned terms.

It is a useful baseline: it is relatively straightforward to reason about and can reveal whether simple features contain useful information. Linear regression is not guaranteed to capture nonlinear relationships or behave well outside the range of its training data. An estimated spend can even be negative; the SQL deliberately shows the raw model output rather than silently changing it.

### Demo

Open [`02_regression.sql`](../demo/console/02_regression.sql):

- In `CREATE OR REPLACE MODEL`, point out `MODEL_TYPE = 'LINEAR_REG'`, `INPUT_LABEL_COLS = ['future_spend']`, and the custom split. The `SELECT` includes the three features and label; neither churn nor the identifier is a feature.
- Run `ML.EVALUATE`. It reports regression metrics on held-out examples. Explain that outputs are estimates of performance on this synthetic split, not guarantees.
- Run `ML.PREDICT`. Highlight `predicted_future_spend` and `customer_id`; the input contains no label. Predictions are examples on development rows, not new customers.

### Interpreting regression metrics

- **Mean absolute error (MAE):** average absolute distance between prediction and actual value. It is in the target's units; if spend is in dollars, MAE is in dollars. Smaller is better for comparable datasets.
- **Mean squared error (MSE):** average squared error. Large mistakes count more, but units are squared.
- **Root mean squared error (RMSE):** square root of MSE, back in target units, with larger errors weighted more strongly.
- **R-squared:** compares the model with a constant-mean baseline; it can be negative, so do not describe it as a guaranteed percentage between zero and one.

Use the metric names returned by `ML.EVALUATE`. Ask whether the observed errors would be acceptable for the decision. Compare with a simple baseline and inspect errors across relevant customer groups before trusting a model.

**Teaching prompt:** A customer actually spends 100 and the model predicts 80. The absolute error is 20. Does that error matter equally for every business decision? Why not?

## 5. Classification: predict a category

### Concept and use case

**Classification** predicts a category. Here the target is binary: `churned = 1` means no purchase in the 90-day outcome period, while `0` means at least one purchase. This is a deliberately simplified, measurable definition, not a universal definition of customer churn.

`LOGISTIC_REG` estimates class probabilities from features. Despite its name, logistic regression is used for classification. A predicted probability is a model score, not certainty that a particular person will or will not churn.

### Demo

Open [`03_classification.sql`](../demo/console/03_classification.sql):

- First show the class counts from the data check. Accuracy can be misleading if one class is much more common.
- Train with `MODEL_TYPE = 'LOGISTIC_REG'` and `INPUT_LABEL_COLS = ['churned']`; the features and evaluation split are the same as in regression. Do not include `future_spend`.
- Explain `ML.EVALUATE` and the decision threshold. Show `ML.PREDICT`, which produces `predicted_churned` and an array of label/probability pairs. The query unnests the array and selects the probability where `label = 1`, then ranks example customers.
- Reinforce that these are development rows and a ranking demonstration. A production workflow would score current eligible customers using features available at the time and evaluate on an appropriate independent holdout.

### Interpreting classification metrics

For churn as the positive class:

| Outcome | Meaning |
|---|---|
| True positive | Predicted churn; customer actually churned |
| False positive | Predicted churn; customer actually returned |
| False negative | Predicted return; customer actually churned |
| True negative | Predicted return; customer actually returned |

- **Accuracy:** fraction of all predictions that are correct; can hide poor performance on a minority class.
- **Precision:** among customers predicted to churn, the fraction who actually churned. Important if interventions are costly or intrusive.
- **Recall:** among customers who actually churned, the fraction identified. Important if missing a potential churner is costly.
- **F1:** harmonic mean of precision and recall; useful for a single summary but does not encode every business cost.
- **ROC AUC:** measures ranking discrimination across thresholds; it does not by itself establish calibration or business value.

Changing the probability threshold changes the balance of false positives and false negatives. The default prediction threshold is not automatically the best business choice. Class definitions, intervention cost, capacity, and potential harm should guide the choice, alongside validation. A probability should not be treated as calibrated without checking.

**Teaching prompt:** If a retention offer is expensive, which error may be costly? If missing a customer at risk is very costly, which metric deserves attention? There is no single correct threshold without the business context.

## 6. Clustering: discover groups

### Concept and use case

**Clustering** is unsupervised: there is no target label. K-means groups rows by similarity in feature space. It learns representative points called **centroids** and assigns each row to a group. ShopSmart uses the same three RFM measurements to explore patterns, not to predict churn or spend.

The demo chooses `NUM_CLUSTERS = 3` for illustration; it is not proof that three is optimal. `STANDARDIZE_FEATURES = TRUE` scales numeric inputs during modeling so that large-value features do not dominate solely due to their units. The displayed profile aggregates the original input columns for interpretation.

### Demo and interpretation

Open [`04_clustering.sql`](../demo/console/04_clustering.sql):

- Show that the training query contains only the three features: no `churned`, `future_spend`, identifier, or label option.
- Run `ML.EVALUATE`. The Davies-Bouldin index summarizes within-cluster spread relative to separation; lower is generally better when comparing compatible models and data, but it does not establish that the groups are meaningful or fair.
- Run `ML.PREDICT` and group by `centroid_id`. Compare counts and average recency, frequency, and monetary value. The numbers and IDs can vary; IDs are not business names and may change between training runs.
- Invite learners to describe observed profiles before assigning tentative business names. Validate that groups are stable, large enough, actionable, and appropriate before using them.

**Teaching prompt:** Which group has the lowest average recency? Does that alone prove those customers are loyal? What other information would you need?

## 7. Compare and reinforce

| | Linear regression | Logistic classification | K-means clustering |
|---|---|---|---|
| Learning style | Supervised | Supervised | Unsupervised |
| Demo label | `future_spend` | `churned` | None |
| Model type | `LINEAR_REG` | `LOGISTIC_REG` | `KMEANS` |
| Output | Numeric estimate | Class and probabilities | Centroid/group assignment |
| Evaluation focus | Prediction error | Errors, class balance, threshold | Separation, stability, usefulness |
| Example decision | Plan a budget | Review a retention audience | Explore customer groups |

Emphasize that the examples share a SQL interface, not identical objectives or metrics. A high score is not a decision, a segment is not a diagnosis, and an association is not a causal explanation.

## 8. Cost, quality, and responsible use

- **Cost:** Creating models, querying data, and storing objects may incur charges. Estimates, billing mode, location, and service-specific pricing matter. Review job details and current pricing, use a small dedicated dataset, and remove resources when finished.
- **Quality:** Check data provenance, missing values, duplicates, representativeness, changing behavior, and whether labels correctly represent the business outcome. Synthetic results cannot establish real-world model performance.
- **Leakage and validation:** Freeze features at the prediction point. Use appropriate time or entity separation, an untouched test set, and monitoring after deployment.
- **Privacy and fairness:** Use only data permitted for the purpose, minimize sensitive information and access, and assess uneven errors and potential impacts on affected groups. Do not infer causation or automatically target people based on this toy example.
- **Operations:** Assign ownership, document assumptions, review results with domain experts, and monitor drift and outcomes. Predictions need a business process, not merely a query.

## 9. Questions learners may ask

**Do I need Python?** Not for these examples. The table, rows, models, evaluation, and predictions are all created or run using SQL in the BigQuery Console.

**Is BigQuery ML a replacement for every ML platform?** No. It is useful when its supported model types and SQL workflow fit the problem. Other tools may be better for requirements outside that scope.

**Why two labels in one table?** They support two separate supervised exercises. Each model sees only its own label; neither future outcome is an input feature.

**Why not train on customer ID?** An ID identifies a row but does not necessarily describe a generalizable behavior. It can introduce spurious patterns. We use it only to create a repeatable teaching split and to identify prediction rows.

**Is the holdout independent?** It is held out from fitting, but not a final production test. The generated IDs and data follow deterministic patterns, and the same development data is used for exploration. Use a separate, representative, appropriately time-separated test for a real deployment.

**Why can predicted spend be negative?** Linear regression is not constrained to nonnegative outputs. Consider the business implications and appropriate modeling or post-processing choices, and evaluate any changes rather than silently assuming the result is valid.

**Does a higher churn probability mean contacting a customer will prevent churn?** No. Prediction is not evidence that an intervention works. Measure intervention effects separately, for example with an appropriate experiment.

**Why are cluster IDs different after retraining?** Cluster labels are arbitrary identifiers; initialization and training can change assignments and numbering. Compare profiles, not ID names alone.

## 10. Troubleshooting and close

| Symptom | Check |
|---|---|
| Dataset or table not found | Correct project ID, dataset name, backticks, statement order, and job location. Refresh Explorer. |
| Access denied | Project billing and the permissions for dataset creation, job creation, and reading/writing dataset objects. Ask an administrator rather than broadly granting access. |
| Table already exists or row count exceeds 1,200 | `CREATE TABLE` is intentionally non-destructive; `INSERT` adds rows on each run. Verify the dedicated dataset and follow the reset guidance in the demo guide. |
| Model not found | Wait for the corresponding training job to succeed, verify the model name/location, and refresh Explorer. |
| Results differ from a prepared screenshot | Models and cluster initialization can produce different outputs; inspect the actual job and data instead of promising specific scores or cluster labels. |
| Training takes too long | Use previously completed model and job results; continue discussing the SQL and interpretation. |

**Closing takeaway:** A SQL user can frame three distinct ML problems, prepare example data, create models, evaluate them, and inspect outputs from the console. The hard part remains asking the right question and validating the answer.

**Cleanup:** Follow the [console cleanup instructions](../demo/console/README.md#clean-up) only after verifying that the dedicated dataset contains nothing needed. Deleting it also deletes all of its tables and models.

## References for slide preparation

- [Create a model using SQL](https://cloud.google.com/bigquery/docs/create-machine-learning-model)
- [Generalized linear model syntax and data splits](https://cloud.google.com/bigquery/docs/reference/standard-sql/bigqueryml-syntax-create-glm)
- [K-means model syntax](https://cloud.google.com/bigquery/docs/reference/standard-sql/bigqueryml-syntax-create-kmeans)
- [ML.EVALUATE](https://cloud.google.com/bigquery/docs/reference/standard-sql/bigqueryml-syntax-evaluate) and [ML.PREDICT](https://cloud.google.com/bigquery/docs/reference/standard-sql/bigqueryml-syntax-predict)
- [Create datasets and location considerations](https://cloud.google.com/bigquery/docs/datasets)
