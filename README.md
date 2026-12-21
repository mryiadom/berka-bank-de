# Berka Bank Data Engineering

The Berka dataset is real data from a Czech bank (1993 to 1998): about 5,300 clients, 1 million transactions, plus accounts, loans, cards and districts.
This repo will become an end-to-end data pipeline that ingests, stores, transforms, serves (dashboards) and monitors that data.
I'm building it to learn the data engineering lifecycle hands-on.

**Status:** Stages 1 and 2 done (raw load, dbt staging, Postgres source, 12 SQL questions in `sql/`). Next: Stage 3, Python, starting with an FX-rates ingestion script (`ingestion/fx_rates.py`).

## What's built

- **Loader:** `ingestion/load_raw.py` uploads the 8 Berka CSVs to Cloud Storage (`berka-bank-de-raw`) and loads them into BigQuery (`berka_raw`).
- **dbt staging:** 8 models, `stg_berka__<table>` (views in `berka_staging`), with clean names, types and dates.
- **Postgres source (in progress):** a local Postgres in Docker holds all 8 tables with primary and foreign keys (`infrastructure/postgres/01_create_raw_tables.sql`). It plays the bank's source system. It isn't connected to the pipeline yet.
- **SQL practice:** Q1–Q5 in `sql/`, answered in BigQuery against the staging views.

## How to run it

```bash
python ingestion/load_raw.py   # CSVs in data/raw/ → GCS → berka_raw (needs gcloud auth application-default login)
cd dbt && dbt build            # builds the staging views in berka_staging
```

## How raw data becomes analytics-ready

![Berka data lifecycle](architecture/lifecycle.png)

1. **Source:** 8 CSV files of Berka bank data, downloaded from Kaggle.
2. **Ingestion:** `ingestion/load_raw.py` uploads each file to the `berka-bank-de-raw` bucket, in a folder named by table and load date. It then loads each file from the bucket into a table in BigQuery. It won't overwrite a file already in the bucket, and it replaces each table so rows aren't duplicated.
3. **Storage:** the bucket keeps the original files as a backup we can reload from. The `berka_raw` dataset holds the same data as tables, with no cleaning.
4. **Transformation:** dbt cleans and models the data in three layers. Staging fixes column names, types and dates. Core organises it into dimension and fact tables. Marts summarise it to answer business questions. Staging is built; core and marts are planned.
5. **Serving:** a Looker Studio dashboard will show the answers as charts (planned).
6. **Monitoring:** dbt tests will check that the data is correct, for example that keys are unique and not missing (planned).

GitHub holds the code; Cloud Storage holds the data.
