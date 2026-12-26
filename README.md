# BigQuery ML with just SQL

A one-hour introductory class: one fictional store (**ShopSmart**), one table, three models, all in BigQuery SQL.

| Question | Technique | BigQuery ML model |
|---|---|---|
| How much will a customer spend? | Regression | `LINEAR_REG` |
| Will they stop ordering? | Classification | `LOGISTIC_REG` |
| Which customers behave alike? | Clustering | `KMEANS` |

## Files

- [index.html](index.html): the slides. Open in a browser. Arrow keys move, `N` shows speaker notes, `O` lists the slides, **SQL kit** copies each statement.
- [LAB.md](LAB.md): every query in order, with expected output and a plain explanation. Use it to rehearse and to teach the demo.

## Agenda

| Minutes | Topic | Slides |
|---|---|---|
| 0 to 7 | The problem, why SQL, the four-step recipe | 1 to 4 |
| 7 to 19 | Build and check the data | 5 to 9 |
| 19 to 26 | Regression and reading the model page | 10 to 12 |
| 26 to 31 | Classification | 13, 14 |
| 31 to 35 | Clustering | 15, 16 |
| 35 to 43 | Combine the models | 17 to 19 |
| 43 to 46 | Warm-start training | 20 |
| 46 to 50 | Production, recap, cleanup | 21, 22 |
| 50 to 60 | Questions and waiting for jobs to finish | |

Run the whole lab once before class, so you know how long training takes and can compare your numbers with the expected ones. You need a Google Cloud project with billing enabled.
