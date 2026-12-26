# BigQuery ML with just SQL

A one-hour introductory class: one fictional store (**ShopSmart**), one table, three models, all in BigQuery SQL.

| Question | Technique | BigQuery ML model |
|---|---|---|
| How much will a customer spend? | Regression | `LINEAR_REG` |
| Will they stop ordering? | Classification | `LOGISTIC_REG` |
| Which customers behave alike? | Clustering | `KMEANS` |

## Files

- [index.html](index.html): the slides. Open in a browser. Arrow keys move, `N` shows speaker notes, `F` goes full screen, `O` lists the slides, **SQL kit** copies each statement.
- [images/](images/README.md): BigQuery console screenshots the slides display, and the list of which to take.
- [LAB.md](LAB.md): every query in order, with expected output and a plain explanation. Use it to rehearse and to teach the demo.

## Agenda

| Minutes | Topic | Slides |
|---|---|---|
| 0 to 8 | Welcome, ShopSmart, why SQL, the four-step recipe | 1 to 6 |
| 8 to 20 | Build and check the data | 8 to 12 |
| 20 to 27 | Regression and reading the model page | 14 to 16 |
| 27 to 32 | Classification | 17, 18 |
| 32 to 36 | Clustering | 19, 20 |
| 36 to 44 | Combine the models | 22 to 24 |
| 44 to 47 | Warm-start training | 25 |
| 47 to 51 | Production, recap, cleanup | 26, 27 |
| 51 to 60 | Questions and waiting for jobs to finish | |

Run the whole lab once before class, so you know how long training takes and can compare your numbers with the expected ones. You need a Google Cloud project with billing enabled.
