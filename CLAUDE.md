# CLAUDE.md — berka-bank-de

Context for Claude Code. Read this first, then `docs/berka_reference.md` for dataset details.

## What this project is
Ricky's GCP data engineering portfolio project. He is following **Luke Barousse's free "Data Engineer Bootcamp"** on YouTube
(https://www.youtube.com/watch?v=ol9_NnC9-cc) but swapping Luke's job-postings data for the **Berka Czech bank dataset**
(PKDD'99, real anonymised 1990s bank data) and building on **GCP + dbt** instead of Luke's DuckDB/MotherDuck.

GitHub: https://github.com/mryiadom/berka-bank-de

## How to help Ricky (important)
- **Guided learning, not answers.** Explain the concept, give a hint or a skeleton, ask a check-question, let him write the SQL. Give full code only for config/boilerplate (YAML, macros, setup commands) or when he asks.
- **When planning, propose a concrete design** (names, structure, grain) rather than asking him to design from scratch.
- When a design is final, also produce something he can show his team (e.g. a README section or diagram).
- Strengths: solid intermediate SQL (joins, CTEs, ROW_NUMBER/QUALIFY), uses BigQuery and Dataform at work.
  Gaps to target: NULL edge cases, MERGE/upserts, dimensional modelling, window functions (deeper), Python beyond basics
  (venvs, error handling, pytest). He is not yet confident writing Python scripts alone — go step by step.

## Course workflow (per lesson)
Ricky does **not** run Luke's queries or use Luke's `data_jobs` data. He watches each lesson for the **concepts only**, then
applies them to Berka. There is no answer key, so Claude should help him verify results (row counts, reconciliations, dbt tests).
1. Watch Luke's lesson for the concept (e.g. JOINs, CTEs, window functions, MERGE).
2. Apply it to a Berka business question from `docs/berka_reference.md` (see "Questions to answer" and the per-chapter map).
   Scratch SQL goes in `dbt/analyses/` (e.g. `analyses/ch1_basics.sql`); dbt compiles analyses/ but never builds them.
3. From Luke's Chapter 2 (~6:57) onward, real work goes into dbt models.
4. Luke uses **no dbt** — he hand-writes CREATE TABLE / MERGE INTO. Ricky builds the same ideas in dbt; Claude should explain
   what each dbt feature automates compared with Luke's hand-written version.

Course map: Fundamentals 0:00–0:47 · SQL Ch1 1:06–6:57 (Project #1 EDA at 5:18) · SQL Ch2 6:57–13:19 (DDL/DML, CTEs,
modelling, date/text/NULL, window functions) · **Project #2 warehouse + marts 13:19** · ChatGPT 15:32 · Python 16:10–25:55 ·
Project #3 Python 25:55. Python section uses a flat Hugging Face copy of the jobs data; for Berka, pull BigQuery marts into pandas.

## Stack and setup (done 2026-11-30)
- GCP project `berka-bank-de`, region **europe-west2** for everything.
- GCS bucket `berka-bank-de-raw` holds the 8 Kaggle CSVs (semicolon-delimited).
- BigQuery `berka_raw`: 8 **native** tables loaded, row counts verified.
- dbt Core + dbt-bigquery in `.venv` (outer folder); dbt reported 1.13.0-b1 (a beta — suspect it if odd errors).
  `requirements.txt` from pip freeze. Activate: `source .venv/bin/activate` (Anaconda `(base)` also active; `conda deactivate` if conflicts).
- `~/.dbt/profiles.yml` (outside repo, by design): profile `berka_bank`, oauth, dataset `berka_staging`, location europe-west2.
  Also contains an unrelated `payments_recon` profile — leave it.
- `macros/generate_schema_name.sql` overrides dbt so `+schema` names are used as-is (no `berka_staging_` prefix).
- Git initialised at outer folder, pushed to GitHub. No licence yet (MIT planned later via GitHub UI).
- **Two dbt engines installed.** dbt Core 1.x in `.venv` (`dbt` when the venv is active) and the dbt Fusion engine 2.0
  at `~/.local/bin/dbt`, installed by the official **dbt VS Code extension (dbt Labs)**, which uses it for lineage, Preview
  (Cmd+Enter in a .sql file) and formatting. Both parse the project cleanly. `dbt format` / `dbt lint` exist only in 2.0.
- `.vscode/settings.json`: `dbt.dbtMajorVersion: v1` (hides some diagnostics), `dbt.formatOnSave`, `dbt.lintFixOnSave`.
- `dbt/.sqlfluff`: templater dbt, dialect bigquery, all-lowercase keywords/functions — the style applied on save.
- Inner dbt folder renamed from `berka_bank/` to `dbt/` (dbt project *name* is still `berka_bank`).

## Repo layout
```
berka_bank/            <- repo root (venv, requirements.txt, .gitignore, CLAUDE.md, docs/, future Python)
└── dbt/               <- dbt project (run dbt commands from here)
    ├── models/staging/   views    -> dataset berka_staging (_sources.yml lives here)
    ├── models/core/      tables   -> dataset berka_core
    ├── models/marts/     tables   -> dataset berka_marts
    ├── seeds/            code translations -> berka_staging
    ├── macros/generate_schema_name.sql
    └── analyses/         scratch SQL for course lessons
```

## Target model design (naming agreed)
| Layer | Objects |
|---|---|
| `berka_raw` | account, client, disp, trans, loan, card, permanent_order (renamed from `order`), district |
| seeds | seed_trans_type, seed_trans_operation, seed_k_symbol, seed_account_frequency, seed_loan_status |
| `berka_staging` | stg_berka__<table> for all 8 (types, PARSE_DATE('%y%m%d'), translations, decoded birth_number, A1–A16 renamed) |
| `berka_core` | dim_account, dim_client, dim_district, dim_date, bridge_account_client (from disp), fact_transactions, fact_loans |
| `berka_marts` | mart_account_activity_monthly (account × month × operation, additive only), mart_loan_risk (incremental, merge strategy), mart_customer |

Planned: dbt tests (unique, not_null, relationships, accepted_values on loan status); partition fact_transactions by month,
cluster by account_id. Raw layer stays exactly as loaded; all cleaning/renaming happens in staging.

## Status / next step
- Setup complete. **Next: watch Luke's SQL Ch1 (1:06 Setup & Basics)** and answer exploration questions Q1–Q3 in `analyses/`.
- Done: `models/staging/_sources.yml` declares all 8 `berka_raw` tables with source and table-level descriptions (grain + raw quirks).
- First model (around Luke's Ch2): `stg_berka__district`. Hold off on staging models until then.
- Open learning questions posed to Ricky (unanswered): why keep raw untouched; seeds vs CASE WHEN for translations;
  why a bridge table beats a list column; could a MERGE'd mart be an external table.

## Gotchas
- `order` is a reserved word → `permanent_order`.
- Dates are YYMMDD integers; `client.birth_number` encodes gender (women: month + 50).
- `district` columns are A1–A16; A12/A15 **did** load as STRING (confirmed) due to a '?' placeholder — cast in staging.
- Loan analysis: only use transactions dated before `loan.date` (avoid leakage).
- BigQuery dataset names: underscores only. Keep bucket and datasets in the same region.
