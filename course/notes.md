# BigQuery ML for Beginners — 1-Hour Teaching Script

**Audience:** Analysts, data engineers, and developers who know basic SQL but are new to machine learning.
**Goal:** Teach the end-to-end machine-learning workflow in BigQuery: prepare data, train a model, evaluate it, and use its output—all with SQL.
**Format:** Instructor-led talk and presenter-run demonstrations using the fictional ShopSmart online store.
**Total time:** 60 minutes, including transitions and short audience questions.

> **How to use this document:** The quoted paragraphs are a ready-to-deliver talk track, not a word-for-word requirement. Text in **[square brackets]** is an instructor cue and is not meant to be read aloud. The SQL is in the `demo/` scripts; run the named statements in BigQuery Studio or use `demo/run_sql.sh`.

## Run of show

| Time | Segment | What learners should take away |
|---|---|---|
| 00:00–05:00 | Welcome and the problem | Why keeping data and modeling together can simplify an ML workflow |
| 05:00–12:00 | BigQuery essentials | Where data and models live, and how to reason about warehouse costs |
| 12:00–20:00 | BigQuery ML workflow | Labels, features, training, evaluation, prediction, and explanation |
| 20:00–27:00 | Demo 1: ShopSmart data and SQL | How the example data is made and a few useful BigQuery features |
| 27:00–37:00 | Demo 2: Churn classification | How to build a labeled dataset, train, evaluate, and prioritize predictions |
| 37:00–45:00 | Demo 3: Forecasting and segmentation | How forecasting differs from classification and how clustering finds groups |
| 45:00–52:00 | Demo 4: Recommendations and generative AI | How purchase behavior and review text can be analyzed from SQL |
| 52:00–60:00 | Costs, responsible use, and close | How to apply the workflow carefully and what to try next |

This schedule is intentionally tight. Model training and remote AI calls can take longer or need permissions. Prepare the project and data before class, pre-run slow models if necessary, and show saved job results rather than waiting if a job runs long. Keep the final eight minutes for the wrap-up.

---

## Before the session

### Instructor setup checklist

- Use a Google Cloud project with billing enabled and access to BigQuery.
- Install and authenticate the `gcloud` and `bq` CLIs. Set the intended project with `gcloud config set project <PROJECT_ID>`.
- Follow `demo/00_setup/README.md` and `demo/README.md`: configure `demo/00_setup/config.sh`, run `setup.sh`, and prepare the dataset.
- Run `demo/01_data/01_generate_data.sql` and `demo/01_data/02_load_csv.sh` as needed. The SQL creates synthetic customers, products, orders, and reviews; the optional CSV is used for the holiday example.
- Prepare the BigQuery Studio tabs for the ShopSmart dataset, query editor, and job history. Keep the demo SQL files open.
- Run the demos in numerical order where possible. The forecasting demo uses the `daily_sales` view created in `02_bigquery_features/features.sql`.
- Prepare the Vertex AI connection and permissions for `07_generative_ai` in advance. Review `demo/07_generative_ai/README.md` and `setup_connection.sh`; the connection location must match the dataset location.
- Consider pre-running the longer churn, forecasting, and recommendation models. Keep their query results available as a backup.
- Data is synthetic and uses `RAND()`, so row counts and model metrics can vary between runs. Do not promise particular results.
- Check current Google Cloud documentation for model availability, IAM requirements, quotas, and pricing before class. These details can change.

### Demo pacing rule

Narrate the purpose of each query before you run it. Do not spend class time debugging credentials, waiting on model training, or reading every SQL line aloud. If a query takes longer than its slot, move to its prepared result and explain what the query does.

---

## 00:00–05:00 — Welcome and why BigQuery ML

### 00:00–01:00 — Welcome

**Say:**

“Welcome. Today we’re going to build a practical picture of machine learning in BigQuery. You do not need to be a data scientist to follow along. If you can read basic SQL—especially `SELECT`, `WHERE`, `GROUP BY`, and joins—you have the foundation we need.

“Our goal is not to turn this hour into a machine-learning theory course. It’s to understand the workflow: prepare the data, train a model, check whether it is useful, and use its predictions. We’ll do that with SQL and a fictional online store called ShopSmart.”

**[Show the agenda. Invite learners to note one task they would like to predict or understand.]**

### 01:00–03:00 — The problem BigQuery ML helps address

**Say:**

“A common machine-learning workflow starts with data in a warehouse. Someone exports it, prepares it in a notebook, trains a model, builds a way to serve predictions, and then moves those predictions back to the warehouse or an application. Every hand-off adds work: data copies, permissions, pipelines, and another place to troubleshoot.

“That workflow is still appropriate for many projects. But sometimes the data is already in BigQuery, the model is a supported type, and the team wants to start with a SQL-based workflow. BigQuery ML—often shortened to BQML—lets us create and use supported models through BigQuery SQL, close to the data.

“That does not mean SQL makes every modeling decision for us, or that we can skip evaluation. It means we can reduce some of the data movement and infrastructure work for the types of models BigQuery ML supports.”

### 03:00–05:00 — Introduce ShopSmart

**Say:**

“We’ll use ShopSmart to make the workflow concrete. It has customers, products, orders, and reviews. We’ll ask five business questions: Which customers may stop ordering? How might sales look over the next month? Can we group similar customers? Which products might a customer be interested in? And what themes appear in customer reviews?

“These are different kinds of problems, so they will not all use the same algorithm. Churn is a classification problem; forecasting is about future values over time; segmentation is an unsupervised clustering problem; recommendations use customer-item behavior; and review analysis can use a generative AI model.

“As we go, keep one question in mind: what decision could someone make with the result, and what would they need to check before trusting it?”

**[Transition:]** “First, let’s orient ourselves in BigQuery, because understanding where data and models live will make the SQL easier to follow.”

---

## 05:00–12:00 — BigQuery essentials

### 05:00–07:00 — What BigQuery is

**Say:**

“BigQuery is Google Cloud’s managed analytics data warehouse. We submit SQL jobs, and Google manages the underlying infrastructure. We don’t create and maintain a database server or a cluster for this demo.

“A useful mental model is that storage and compute are managed separately. Your tables persist as data; queries and model-training jobs use compute to process that data. Depending on the project’s edition and billing setup, costs may be based on bytes processed, slots, or other service-specific pricing. We’ll come back to cost at the end.

“The hierarchy you’ll see in the console is project, dataset, then objects such as tables, views, and models. A BigQuery ML model is a managed object in a dataset, much like a table is. We can create it with SQL and refer to it in later SQL statements.”

**[Show the project and dataset in BigQuery Studio. Point out the tables, view, and—if already trained—models.]**

### 07:00–09:00 — The data and query loop

**Say:**

“Data can get into BigQuery in several ways: loading files, running SQL to create or transform tables, streaming, or querying data in Cloud Storage through external tables. Our demo creates most of its data with SQL so we can focus on the workflow without spending time on a separate application.

“Before running a query, look at its scope. Which tables does it read? Does it select only the columns it needs? Does it filter on a partition column? BigQuery Studio can show an estimate of bytes processed before execution. That estimate is a useful planning aid—not a replacement for checking actual job details and your billing configuration.”

**[Show the query editor and, if available, the bytes-processed estimate for a small query. Point out query history/job details.]**

### 09:00–11:00 — Three helpful warehouse features

**Say:**

“We’ll use three warehouse features today. First, partitioning can organize a table by a column such as order date, so a filter on that date can limit which partitions are scanned. Second, clustering can organize data within the table by columns that are often filtered or grouped, such as customer ID. Third, views give us a named, reusable query.

“These features help us work with data; they are not machine-learning algorithms. Good table design and good feature SQL make the modeling workflow easier to understand and can help manage query work.”

**[Point out the partitioned and clustered orders table, and the `daily_sales` view if it already exists.]**

### 11:00–12:00 — Transition to models

**Say:**

“One more useful feature is `INFORMATION_SCHEMA`, which lets us query metadata about datasets and jobs. We’ll see it briefly in the demo. Now that we know where data and models live, let’s talk about the four-step modeling loop we’ll repeat all hour.”

---

## 12:00–20:00 — BigQuery ML workflow

### 12:00–14:00 — Label and features

**Say:**

“A supervised model learns from examples that include an answer. The answer we want it to learn is called the label. The input columns it uses are called features.

“For churn, we need to define ‘churn’ in a way we can measure. In this demo, we choose a cutoff date. We summarize orders before that date as features, then look at whether a customer placed an order during the following period. That future outcome becomes the label. A customer with no order in that period is labeled as churned for this exercise.

“The time boundary matters. If we accidentally include information from after the cutoff among the features, we leak the answer into the inputs. That can make evaluation look much better than the model’s real-world performance. A valid training setup must use information that would actually have been available at prediction time.”

**[Write or point to the simple diagram: past behavior → features; future outcome → label.]**

### 14:00–16:00 — Train and evaluate

**Say:**

“In BigQuery ML, training commonly starts with `CREATE MODEL`. We choose a model type in its options, then provide a `SELECT` statement containing the training examples. For our churn example, that model type is `BOOSTED_TREE_CLASSIFIER`.

“The model needs examples to learn from, but we also need examples to check it. Here the SQL specifies `AUTO_SPLIT`, which asks BigQuery ML to divide the data for training and evaluation. For a real forecasting or time-dependent problem, we would pay special attention to a time-based split instead of assuming a random split answers the right question.

“After training, `ML.EVALUATE` reports metrics. The right metric depends on the decision. For classification, precision asks: among the customers we flagged, how many were actually positive? Recall asks: among all positive cases, how many did we find? Accuracy alone can be misleading when one class is much more common than another.”

### 16:00–18:00 — Predict and explain

**Say:**

“Once we’re satisfied enough to inspect the model further, `ML.PREDICT` applies it to input rows. The output is not automatically a business decision. It’s information for a workflow—for example, a list of customers for a retention team to review.

“BigQuery ML also has model-specific evaluation and explanation functions. In the churn demo, we’ll look at `ML.GLOBAL_EXPLAIN` to see which features contributed to the model overall. That can help us ask better questions, but it does not prove that a feature causes churn. A feature-importance result is not a causal explanation.”

**[Show the four-step loop: `CREATE MODEL` → `ML.EVALUATE` → `ML.PREDICT` → explain/monitor.]**

### 18:00–20:00 — Match the model to the question

**Say:**

“The model type depends on what we’re asking. `LOGISTIC_REG` or a boosted-tree classifier can classify an outcome. A regression model predicts a numeric value. `ARIMA_PLUS` is one BigQuery ML option for time-series forecasting. `KMEANS` groups examples without a label. `MATRIX_FACTORIZATION` can learn from user-item interactions for recommendations. Remote models can connect BigQuery to supported models in Vertex AI for generative AI tasks.

“These are examples, not a recommendation to use every model. We should start with the question, the data we have, and how we’ll evaluate success. Let’s see what data the ShopSmart examples actually use.”

**[Transition:]** “We’ll first inspect the data and a few useful BigQuery features, then build our first model.”

---

## 20:00–27:00 — Demo 1: ShopSmart data and SQL

### 20:00–22:00 — Show the data

**Say:**

“The demo data is synthetic. The setup creates customers and products, then generates orders across dates. It also creates a small sample of reviews. The values are invented for teaching; they are not evidence about real customers or a real business.

“Open the dataset and let’s confirm what is there. We have customers, products, orders, and reviews. The generator uses `GENERATE_ARRAY`, `UNNEST`, joins, date functions, and `RAND()`. The random values make the data vary between runs, so row counts and model metrics can change.”

**[Show the tables. If the count query has been run, show its output without promising exact counts. The generator is intended to create about 10,000 customers, 200 products, and roughly 60,000 orders.]**

### 22:00–25:00 — Partition pruning and a view

**Say:**

“The orders table is partitioned by `order_date` and clustered by `customer_id`. Let’s compare a count filtered to June 2025 with a count across the full table. Notice the query estimate and the job details. The point is not just that one query is shorter; it’s that filtering on the partitioning column can reduce the data scanned.

“Now I’ll create the `daily_sales` view. It groups orders by day and calculates revenue as quantity times unit price. A view stores the query definition, so we can reuse this daily summary without repeating the aggregation in every later query.”

**[Run the date-filtered and unfiltered count statements separately from `demo/02_bigquery_features/features.sql`. Then create `daily_sales`.]**

### 25:00–27:00 — Show analysis and metadata

**Say:**

“Here’s a seven-day moving average using a window function. It gives us a smoothed view of recent daily revenue. The same SQL skills we already use for analytics can help create features for a model.

“And this metadata query reads `INFORMATION_SCHEMA.TABLE_STORAGE` to show table sizes and row counts. We can also join orders to products to compare revenue by category. The lesson is that data exploration and feature creation are part of machine learning; the model statement is only one part of the work.”

**[Run or show the moving-average and metadata queries. If time is tight, point out the category aggregation in the script rather than running it.]**

**[Transition:]** “Now that we’ve seen the raw ingredients, let’s define a target and train a model to prioritize customers for follow-up.”

---

## 27:00–37:00 — Demo 2: Churn classification

### 27:00–30:00 — Define the prediction and build features

**Say:**

“Our business question is: based on information available before a cutoff date, which customers might not place an order in the following 90-day period?

“Look at the feature-building query in `demo/03_churn_classification/churn.sql`. It summarizes order history before October 2, 2025. Recency is how many days since the customer’s last order at the cutoff. Frequency is the number of orders, and monetary is the total spend. We also include country, signup channel, support tickets, and customer tenure.

“Then the query looks after the cutoff to determine whether each customer ordered during the future period. That becomes the `churned` label. Customers without a qualifying order are labeled one; customers with an order are labeled zero. This is a teaching definition of churn—not a universal business definition.

“We deliberately keep `customer_id` out of the model inputs. It identifies a row, but it is not a meaningful behavioral signal for this question. Before we train, we also inspect the counts for each label. If one class dominates, that affects how we interpret the metrics.”

**[Show the feature query, class-balance query, and explain the past/future boundary. Do not read every CTE aloud.]**

### 30:00–33:00 — Train the classifier

**Say:**

“Here is the model statement. `CREATE OR REPLACE MODEL` saves a model in the dataset. The options specify `BOOSTED_TREE_CLASSIFIER`, set `churned` as the label, choose `AUTO_SPLIT`, and enable global explanation. The query selects the feature table while excluding the customer ID.

“Training is a BigQuery job, so we can inspect it in job history. Depending on project capacity and current service behavior, this can take longer than a live teaching slot. If we’ve pre-trained the model, we’ll use the saved model and discuss this statement rather than wait.

“The key point is the interface: the training data is a SQL query and the model is a dataset object. But training a model is not the same thing as proving it is good.”

**[Run the statement if time and preparation allow; otherwise open the prepared model and its job history.]**

### 33:00–35:00 — Evaluate and explain

**Say:**

“`ML.EVALUATE` returns classification metrics such as precision, recall, accuracy, F1 score, log loss, and ROC AUC. We should not choose a model based on one number without understanding the task. If contacting a customer has a cost, precision may matter. If missing a likely churner is the bigger concern, recall may matter more.

“Next, `ML.GLOBAL_EXPLAIN` helps us inspect which features influenced the model overall. In this synthetic data, recency may be prominent because of how the generator creates order behavior. That is a property of the constructed example, not a discovery about actual customer behavior. Also, feature importance describes association in the model; it does not show that changing a feature will change the outcome.”

**[Show the evaluation results and global explanation. Point out where the model is in the console.]**

### 35:00–37:00 — Turn scores into a next step

**Say:**

“Finally, `ML.PREDICT` returns predictions for rows we supply. The query unnests the predicted probabilities, keeps the probability for the churned class, sorts customers from highest to lowest, and shows the top 20.

“That list is not an instruction to automatically send an offer. A responsible next step might be to review the highest-scoring customers, compare the cost and benefit of outreach, and test a retention intervention. We would also monitor how performance changes over time and check whether the model behaves fairly across relevant customer groups.

“We’ve now completed the supervised workflow: define the label, build features from eligible data, train, evaluate, explain, and produce predictions. Next we’ll compare that with a time-series forecast and unlabeled segmentation.”

---

## 37:00–45:00 — Demo 3: Forecasting and segmentation

### 37:00–41:00 — Forecast daily sales

**Say:**

“The first question is different now: what might daily revenue look like over the next 30 days? We are predicting a value indexed by time, so we use a time-series model rather than a churn classifier.

“The forecast script uses the `daily_sales` view and creates an `ARIMA_PLUS` model. It identifies the timestamp column and the revenue column. The options ask the model to choose ARIMA settings automatically and provide the US holiday region.

“`ML.FORECAST` asks for a 30-day horizon and a 90-percent confidence level. The output includes a forecast and lower and upper prediction bounds. Those bounds express uncertainty; they are not a guarantee that future revenue will fall inside them.

“We can also look at `ML.EXPLAIN_FORECAST` for model components and `ML.DETECT_ANOMALIES` for points the model considers unusual under the selected threshold. `ML.ARIMA_EVALUATE` helps evaluate the model. In a real planning process, we would compare forecasts against a time-based holdout and against a simple baseline.”

**[Open `demo/04_sales_forecasting/forecast.sql`. Show the training statement, forecast output, and—if already run—the model evaluation or anomaly output. Keep the explanation focused on timestamp, horizon, interval, and uncertainty.]**

### 41:00–45:00 — Segment customers

**Say:**

“Our next question is not ‘what is the label?’ We have no segment labels. We want to see whether customers with similar purchasing patterns form groups.

“The segmentation script calculates three RFM-style features: recency, frequency, and monetary value. It trains a `KMEANS` model with four clusters and standardizes the features. Standardization matters because these quantities have different scales; without it, a large numeric range can dominate distance calculations.

“`ML.PREDICT` assigns each customer a centroid ID. We then group by that ID and inspect average recency, frequency, and spend. Only after inspecting those profiles might a business team give a cluster a name such as ‘frequent high spenders’ or ‘recently inactive.’ The model itself does not know what ‘VIP’ means.

“The number four was chosen for this demonstration, not discovered as the one true answer. In a real project we would compare candidate cluster counts, examine stability and usefulness, and ask whether the groups lead to a meaningful action.”

**[Show `demo/05_customer_segmentation/segments.sql`, especially the feature query and centroid profile results. Avoid labeling a segment unless the observed profile supports it.]**

**[Transition:]** “We’ve seen labels, time, and clusters. One more common pattern is learning from customer-product interactions.”

---

## 45:00–52:00 — Demo 4: Recommendations and generative AI

### 45:00–48:00 — Product recommendations

**Say:**

“For recommendations, the question is: given past customer behavior, which products might be relevant to each customer? The demo aggregates order quantities by customer and product to create implicit feedback. A purchase is a signal of interaction, even though we do not have an explicit star rating for every customer-product pair.

“The model is `MATRIX_FACTORIZATION` with `feedback_type` set to `IMPLICIT`. The SQL identifies the user, item, and interaction columns. `ML.RECOMMEND` produces candidate products and scores for selected customers, and the query keeps the top five per customer.

“A recommendation score is not a promise that someone will buy a product. We would evaluate recommendations against an appropriate holdout, consider popularity and diversity, and decide how to handle products a customer has already bought. Depending on billing configuration, matrix factorization may require reserved capacity; check the current BigQuery ML documentation before running this demo.”

**[Show the interaction aggregation and top-five result from `demo/06_recommendations/recommend.sql`. If the model has not been pre-run, describe the SQL and use a saved result.]**

### 48:00–51:00 — Analyze review text with a remote model

**Say:**

“The last example works with text. We create a remote model connected to Gemini in Vertex AI, then call `ML.GENERATE_TEXT` from SQL. One query asks for sentiment and a short topic for a sample of reviews. Another combines low-rated reviews and asks for a summary of complaints and possible fixes.

“This is a different kind of model and a different service boundary. It needs a BigQuery connection, permissions, an enabled Vertex AI API, a compatible location, and it can incur Vertex AI charges based on the current service pricing. We set it up before class and use only a small sample in the live demo.

“Generated text can be wrong, incomplete, or inconsistent. Treat the response as a draft for human review, especially before using it to make customer, product, or policy decisions. Model endpoints and response formats can change, so check the current documentation if the example needs updating.”

**[Show the remote-model definition and one result from `demo/07_generative_ai/genai.sql`. Do not send a large collection of reviews live.]**

### 51:00–52:00 — Connect the examples

**Say:**

“Across these examples, the SQL interface stays familiar, but the question, model, input structure, and evaluation change. That’s why we start with the problem rather than trying to use one algorithm for everything.”

---

## 52:00–60:00 — Costs, responsible use, and close

### 52:00–54:00 — Cost and performance

**Say:**

“Before using any of these workflows on a production dataset, understand how the relevant services are billed. Query processing may be billed by bytes processed or by capacity, depending on the project. BigQuery ML model training and prediction pricing depends on the model type and current billing rules. Remote generative AI calls can have separate Vertex AI charges.

“Use the console estimate and job details to understand query processing. Start with a small, representative sample when experimenting. Select only the columns you need, filter early where appropriate, and pay attention to partitioning. For each model type, check the current pricing and quota documentation; do not assume that all models have the same cost.”

**[Show job details or a query estimate if available. Do not quote a price unless you have checked current pricing for the project and model.]**

### 54:00–56:00 — Quality, leakage, and responsible use

**Say:**

“A reliable workflow needs more than a successful `CREATE MODEL`. Define the outcome in business terms. Make sure features would be available at the time of prediction. Use an evaluation split that reflects how the model will be used. Compare to a baseline. Inspect errors and relevant groups, and monitor performance as data changes.

“Our data is synthetic, and our results are demonstrations of mechanics—not evidence that the models will perform well on real business data. A real project also needs data-quality checks, access controls, privacy review, and a plan for what people do when a prediction is uncertain or incorrect.

“For features we reuse, keep the SQL understandable and consistent. BigQuery ML’s `TRANSFORM` clause can make explicit preprocessing part of the model workflow; use it when the transformations need to be applied consistently at training and prediction time. Review the current model documentation for what preprocessing is supported.”

### 56:00–58:00 — Recap the learning path

**Say:**

“Let’s recap the repeatable pattern:

“First, turn the business question into a precise target. Second, create a query that gives one appropriate training example per row, with features that are valid at prediction time. Third, create a model with the type that matches the question. Fourth, evaluate it with metrics that match the decision. Fifth, inspect predictions and explanations, and decide how they fit into a human or application workflow.

“In BigQuery ML, that often looks like `CREATE MODEL`, then `ML.EVALUATE`, then `ML.PREDICT`—with SQL preparing the data around those steps. Forecasting, clustering, recommendations, and generative AI adapt that pattern to different problems.”

### 58:00–60:00 — Close and next steps

**Say:**

“If you want to continue after class, start by changing one question or one feature in the ShopSmart example. Then try the workflow on a small dataset you understand well. Keep a baseline, write down how you define success, and check the current documentation for model limitations, permissions, and cost.

“The key takeaway is not that every machine-learning problem belongs in SQL. It’s that when your data is in BigQuery and a supported model fits your need, you can build a useful first workflow close to the data—with familiar SQL and without pretending that training is the same as validation.

“Thank you. What is one prediction or analysis you can imagine trying with your own data?”

**[Take one or two questions if time allows. If there are no questions, point learners to the official BigQuery ML introduction and the demo README.]**

---

## Instructor reference: demo sequence

| Demo | Files | Key ideas to narrate |
|---|---|---|
| Setup and data | `demo/00_setup/`, `demo/01_data/` | Project, dataset, synthetic data, `GENERATE_ARRAY`, `RAND()` |
| Warehouse features | `demo/02_bigquery_features/features.sql` | Partition pruning, clustering, views, window functions, `INFORMATION_SCHEMA` |
| Churn | `demo/03_churn_classification/churn.sql` | Leakage boundary, labels/features, boosted trees, metrics, explanation, probabilities |
| Forecasting | `demo/04_sales_forecasting/forecast.sql` | Timestamp and value columns, horizon, prediction interval, anomalies |
| Segmentation | `demo/05_customer_segmentation/segments.sql` | RFM features, standardization, centroids, interpreting clusters |
| Recommendations | `demo/06_recommendations/recommend.sql` | Implicit feedback, user/item columns, top-N results |
| Generative AI | `demo/07_generative_ai/` | Remote model, connection, `ML.GENERATE_TEXT`, review generated output |
| Cleanup | `demo/08_cleanup/` | Remove demo resources after the session if no longer needed |

## If the session is running late

1. Do not skip the churn definition or evaluation explanation; those are the core learning outcomes.
2. Show prepared results for model jobs instead of waiting for training or remote calls.
3. In the warehouse-features demo, prioritize partition filtering and `daily_sales`; mention metadata and category aggregation without running every query.
4. In the second demo block, show the forecast result and explain clustering from its SQL rather than running both models from scratch.
5. Keep the cost, leakage, and final recap. Shorten audience discussion before removing those safeguards.
