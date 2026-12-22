# CLAUDE.md — berka-bank-de

Context for Claude Code. Read this first, then @docs/project_instructions.md (how to work with Ronald, course schedule) and `docs/berka_reference.md` for dataset details.

## What this project is
Ricky's GCP data engineering portfolio project, built on the **Berka Czech bank dataset** (PKDD'99, real anonymised 1990s bank data) on **GCP + dbt**.
The plan is the **"Data Engineering Course: Berka Bank Edition"** (https://claude.ai/artifact/MXtQJMn5DWy9i8NkbeAM5q): 9 core stages plus an optional streaming stage, Week 1 starts 7 Dec 2026.
It replaced the old "Data Engineering Roadmap: Berka Bank Edition" doc on 21 Dec 2026.
It is the only plan: don't suggest new courses, tools or repos. Work out the current stage from today's date.
Corey Schafer's YouTube videos are the main Python teacher (Stage 3). Luke Barousse's free Data Engineer Bootcamp
(https://www.youtube.com/watch?v=ol9_NnC9-cc) is one learning resource inside the course (mainly for SQL concepts), not the plan itself. Ricky swaps Luke's job-postings data for Berka and uses dbt instead of DuckDB/MotherDuck.

GitHub: https://github.com/mryiadom/berka-bank-de

## How to help Ricky (important)
- **Guided learning, not answers.** Explain the concept, give a hint or a skeleton, ask a check-question, let him write the SQL. Give full code only for config/boilerplate (YAML, macros, setup commands) or when he asks.
- **When planning, propose a concrete design** (names, structure, grain) rather than asking him to design from scratch.
- When a design is final, also produce something he can show his team (e.g. a README section or diagram).
- Whenever we create a bucket, dataset, table, topic, service account or similar, give the exact name and the command or console step.
  Naming: lowercase; buckets use hyphens (`berka-bank-de-<purpose>`); BigQuery datasets use underscores (`berka_*`); staging models
  `stg_berka__<table>`; seeds `seed_*`; core `dim_*` / `fact_*` / `bridge_*`; marts `mart_*`; service accounts `sa-<job>`;
  git branches `feat/<what>`; commits like `stage3: add incremental load for trans`. Every week ends with a commit.
- Never ask Ricky to paste passwords, keys or tokens.
- Strengths: solid intermediate SQL (joins, CTEs, ROW_NUMBER/QUALIFY), uses BigQuery and Dataform at work.
  Gaps to target: NULL edge cases, MERGE/upserts, dimensional modelling, window functions (deeper), Python beyond basics
  (venvs, error handling, pytest). He is not yet confident writing Python scripts alone — go step by step.

## Using Luke's bootcamp (a SQL resource within the course)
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
Project #3 Python 25:55. Luke's Python and pandas chapters are not used: Stage 3 is taught with Corey Schafer's videos and the course has no pandas.

## Stack and setup (done 2026-11-30)
- GCP project `berka-bank-de`, region **europe-west2** for everything.
- GCS bucket `berka-bank-de-raw` holds the 8 Kaggle CSVs (semicolon-delimited).
- BigQuery `berka_raw`: 8 **native** tables loaded, row counts verified.
- **dbt v2 (2.0.20, checked 22 Dec 2026)** is the only dbt Ricky uses. It is the standalone program at `~/.local/bin/dbt`
  (update with `dbt system update`), not a pip package, so it isn't in `.venv` or `requirements.txt`. BigQuery support is built in:
  don't install `dbt-core` or `dbt-bigquery` (those are v1). `dbt debug` checks passed against `berka-bank-de`.
- Python venv: `.venv` (outer folder), Python 3.12. Activate: `source .venv/bin/activate` (Anaconda `(base)` also active; `conda deactivate` if conflicts).
- `~/.dbt/profiles.yml` (outside repo, by design): profile `berka_bank`, oauth, dataset `berka_staging`, location europe-west2.
  Also contains an unrelated `payments_recon` profile — leave it.
- `macros/generate_schema_name.sql` overrides dbt so `+schema` names are used as-is (no `berka_staging_` prefix).
- Git initialised at outer folder, pushed to GitHub. No licence yet (MIT planned later via GitHub UI).
- The official **dbt VS Code extension (dbt Labs)** gives lineage, Preview (Cmd+Enter in a .sql file) and formatting.
  `dbt format` / `dbt lint` are v2 commands.
- `.vscode/settings.json`: `sqltools.highlightQuery: false` (removes the blue query highlight). It has no dbt keys; the old `dbt.dbtMajorVersion: v1` was removed on 22 Dec 2026, so don't add it back.
- `dbt/.sqlfluff`: templater dbt, dialect bigquery, all-lowercase keywords/functions, 2-space indent, max_line_length 60 (Ricky wanted BigQuery-console-like layout; 60 chosen over 40 for readable expressions).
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

Course folders at the repo root (added at the start of Stage 1): `architecture/`, `data/raw/`, `data/processed/`, `ingestion/`, `sql/`,
`orchestration/`, `tests/`, `monitoring/`, `infrastructure/`, `dashboards/`, `notes/`. The `dbt/` folder plays the role of the course's `transformations/`.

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
- **dbt project parked (22 Dec 2026):** at Ricky's request the whole `dbt/` folder now lives in `backup/dbt/` (see `backup/README.md`). He is setting up dbt himself while following a YouTube video and wants to write the queries himself. Don't set dbt up, recreate it or move it back until he asks; restoring is `git mv backup/dbt dbt`. On 22 Dec 2026 dbt was also removed from `.venv` and `requirements.txt`, the dbt keys were removed from `.vscode/settings.json`, and the 8 `stg_berka__*` views were dropped from BigQuery (`berka_staging` is now an empty dataset). Later that day Ricky moved to dbt v2 (see Stack and setup), so dbt-core and dbt-bigquery are not needed. The parked project was built on v1 and hasn't been run on v2 yet. The layout and model notes below describe the parked project.
- Setup complete. Follow the course by date: Stage 1 (Fundamentals) done 13 Dec 2026; Stage 2 (SQL, Postgres in Docker, Appendix A queries in `sql/`) done 14-20 Dec 2026. Break 21 Dec-3 Jan, then Stage 3 (Python) 4-24 Jan 2027. Dates for every stage are in `docs/project_instructions.md`.
- **Stage 3 (Python), as set by the course doc:** `ingestion/fx_rates.py` must fetch daily **CZK to GBP only** for **1993-1998** (Berka's years; the euro began in 1999), one request per month, check each response (status 200 and expected fields, raise on failure) and save the raw JSON unchanged under `data/raw/frankfurter/fx_rates/<load date>/` (a second run overwrites the same folder). Then retries/logging/`.env`/type hints, load to `gs://berka-bank-de-raw/frankfurter/fx_rates/<load date>/fx_rates.json` and `berka_raw.fx_rates`, and pytest with a saved fixture. Corey Schafer's videos are linked in the course doc.
- `ingestion/fx_rates.py` first version is committed on `feat/fx-rates` (`cf329f3`). It still fetches 2026 GBP and EUR with `raise_for_status` only, so it needs the changes above. Stage 3 officially starts 4 Jan 2027.
- Done: `models/staging/_sources.yml` declares all 8 `berka_raw` tables with source and table-level descriptions (grain + raw quirks).
- Done (2026-11-30, committed `61f399f`): all 8 staging models (`stg_berka__*.sql`, views in `berka_staging`) are cleaned
  and renamed, using a `source` CTE → `renamed` CTE layout. All build. Ricky wrote most of the cleaning; at his request
  Claude fixed `partner_account` (0 → NULL) in trans and wrote the district model.
  **Default stays: Ricky writes SQL himself by investigating** — give hints and check his work; don't write
  rename/cleaning SQL or TODO hints into models unless he asks.
- Staging naming: snake_case English, keys `_id`, dates `_date`, same meaning = same name (`purpose_code` in both trans
  and permanent_order). Czech codes are still untranslated (`*_code` columns); no signed amount yet.
- **dbt tests on staging** (unique, not_null, relationships, accepted_values) in a YAML file beside the models: a head start, parked until the course reaches its dbt stage (Stage 4; earlier stages come first).
- Optional tidy-ups not done: `safe.parse_date` still used in trans, card and client; `amount` in trans could be
  `transaction_amount`; ST06 column-order lint warnings in loan, trans and district.
- Open learning questions posed to Ricky (unanswered): why keep raw untouched; seeds vs CASE WHEN for translations;
  why a bridge table beats a list column; could a MERGE'd mart be an external table.

## Gotchas
- `order` is a reserved word → `permanent_order`.
- Dates are YYMMDD integers; `client.birth_number` encodes gender (women: month + 50).
- `district` columns are A1–A16; A12/A15 **did** load as STRING (confirmed) due to a '?' placeholder — cast in staging.
- Loan analysis: only use transactions dated before `loan.date` (avoid leakage).

### Data profile findings (berka_raw, checked 2026-11-30)
Answer-level numbers were deliberately NOT shared with Ricky; use them only to check his results.
- Integrity is clean: all 8 PKs unique, 0 orphans on all 8 FKs, every YYMMDD date parses, loan `payments*duration = amount` for all loans.
- `trans.type` has a **third value `VYBER`** (16,666 rows, all operation VYBER, cash withdrawal) not in the original docs — treat as debit.
- Blanks were loaded as **empty strings, not NULL**: `operation` = '' on 183,114 rows (all are UROK interest credits);
  `k_symbol` = '' 481,871, ' ' 53,433, NULL 10; `permanent_order.k_symbol` blank 1,379. `bank` empty on 782,812 rows (no partner);
  `account` is NULL on 760,931 of those and 0 on the other 21,881.
- **PARSE_DATE('%y%m%d') century trap:** %y maps 00–68 to 20xx, so 4,087 of 5,369 birth dates parse into the 2000s. Build the
  date manually with 19xx. Birth years 1911–1987.
- **Running balance (Q8):** `trans_id` is NOT chronological within a day. Ordered by (date, trans_id) only ~50% of rows chain;
  on single-transaction days 98.7% match; a day-level check (prev close + net = close) matches ~94%. 14 rows have amount 0.
- `amount` is always ≥ 0; sign comes from `type`. 288 accounts go negative at some point.
- Account activity grows strongly 1993→1998 (accounts opened up to 1997-12), so raw volume trends are partly customer growth.
- Loans: one per account max; durations 12/24/36/48/60 only; every loan has ≥102 days of account history before `loan.date`.
  Defaults (B+D) are few, so size × duration cells get very small. Running loans (C/D) are not finished.
- District: only district 69 (Jesenik) has '?' in A12 and A15; the 1996 columns A13/A16 are complete. 32 of 77 districts have
  zero defaults → too sparse per district; aggregate to the 8 regions (A3) or use rates with care. Prague is a single district.
- Cards: issued is text 'YYMMDD 00:00:00'; all cards belong to OWNER dispositions; junior cards go to clients born 1974–82.
- Every client has exactly one account; accounts have exactly one OWNER and at most one DISPONENT.
- Pension (DUCHOD) credits are all PRIJEM / PREVOD Z UCTU; **no pension account has a loan**.
- BigQuery dataset names: underscores only. Keep bucket and datasets in the same region.
