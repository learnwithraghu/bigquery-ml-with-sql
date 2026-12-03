# 00 — Set up the Google Cloud project

## Purpose

Prepare the project and dataset that every later demo uses. The dataset is the container for ShopSmart's tables, views, and BigQuery ML models.

## What the setup script does

`setup.sh` reads `PROJECT_ID`, `LOCATION`, and `DATASET` from your environment. It sets the active `gcloud` project, enables the BigQuery, BigQuery Connection, and Vertex AI APIs, creates the dataset in the selected location, and lists the project's datasets.

## Before you run it

- Make sure billing is enabled and you are authenticated with `gcloud` and `bq`.
- Confirm you have permission to enable APIs and create datasets.
- Choose a project and location intentionally. The dataset and later BigQuery connection must use compatible locations.

## Run it

From the `demo/` directory:

```bash
cp 00_setup/config.sh.example 00_setup/config.sh
# Edit 00_setup/config.sh: set PROJECT_ID and LOCATION; DATASET/CONNECTION may also be changed.
source 00_setup/config.sh
bash 00_setup/setup.sh
```

The example configuration uses dataset `shopsmart` and connection `gemini_conn`. Keep the configuration sourced in the terminal where you run the later scripts.

## What to check

In BigQuery Studio, confirm that the dataset exists in the intended project and location. It will be empty at this stage; the next folder creates the example data.
