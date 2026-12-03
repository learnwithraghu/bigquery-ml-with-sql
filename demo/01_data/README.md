# 01 – Create & load data

1. `bash ../run_sql.sh 01_data/01_generate_data.sql` (run from `demo/`) – builds `customers`, `products`, `orders`, `reviews` (~1 min).
2. `bash 02_load_csv.sh` – loads `holidays.csv` with `bq load`.

Show in console: table schema, preview, details tab (row count, size, partitioning on `orders`).
Talking point: no external data needed – SQL generates realistic data with `GENERATE_ARRAY` and `RAND()`.
