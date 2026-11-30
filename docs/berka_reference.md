# Berka reference

Real anonymised data from a Czech bank, 1993–1998 (PKDD'99 Discovery Challenge). Source: Kaggle
"The Berka Dataset" (marceloventura, CC0). Original docs: https://sorry.vse.cz/~berka/challenge/pkdd1999/berka.htm

## The problem
The original brief: a bank wants to tell **good clients** (offer them more services) from **risky clients** (watch them
closely). Everything in this project serves that: understand behaviour, spot default risk early, find good card candidates.

## Questions to answer

### Exploration (Luke SQL Ch1 + Project #1 concepts: SELECT, filters, aggregates, JOINs)
1. How do transaction volume and value change month by month, 1993–1998?
2. What is the mix of operations (cash, card, bank transfer), and is card usage growing?
3. Which districts hold the most accounts, and does district average salary (A11) track average account balance?
4. How many accounts have more than one client, and do shared accounts behave differently?
5. What share of loans defaulted (status B or D), by loan size and duration?

### Modelling and cleaning (Luke SQL Ch2: data types, DDL/DML, modelling, date/text/NULL functions)
6. What is the client age and gender mix once `birth_number` is decoded?
7. Which transactions have missing/blank characterisation codes, and what should they map to?
8. Does each account's recorded `balance` agree with the running sum of its transactions? (window function data-quality test)

### Risk and segmentation (Luke Ch2 window functions + Project #2 marts)
9. Do defaulted borrowers show warning signs *before* the loan — negative balance, overdraft penalty interest (SANKC. UROK)?
10. Which clients look like good credit-card candidates: steady credits, no penalties, no card yet?
11. How do district unemployment and crime rates relate to loan default rates?
12. Which accounts receive a pension (DUCHOD), and how does their spending differ?

### Pipeline (Project #2 concepts, built in dbt)
13. What grain should each mart be, and why only additive measures?
14. How would a new month of transactions update the marts without a full rebuild (MERGE / dbt incremental)?
15. What tests stop bad data reaching the marts (unique keys, no orphan account_ids, valid status codes)?

**Leakage trap:** for Q5 and Q9 only use transactions dated before `loan.date`.

## Luke's chapters → what to do on Berka
| Luke chapter (time) | Concept | Berka work |
|---|---|---|
| Ch1 Setup & Basics (1:06), Operators & Functions (1:39) | SELECT, WHERE, GROUP BY | Q1, Q2 |
| Ch1 Terminal, DuckDB, VS Code (2:42–4:16) | Local dev workflow | Running SQL files / dbt from VS Code terminal |
| Ch1 Data Modeling & JOINs (4:16) | Facts, dims, keys | Q3, Q4; sketch the star schema |
| Project #1 EDA (5:18) | Answering business questions | Q1–Q5 written up in README |
| Ch2 Data Types, DDL & DML (6:57) | Types, CREATE/INSERT | Staging models: correct types, PARSE_DATE |
| Ch2 Subqueries & CTEs (8:17) | Query structure | Refactor Q1–Q5 with CTEs |
| Ch2 Data Modeling Pt.2 (9:32) | Normalisation, bridge tables | core: dims, bridge_account_client, facts |
| Ch2 Date, Text & NULL (10:16) | Cleaning | Q6, Q7; seeds for code translations |
| Ch2 Window Functions (11:13) | LAG, running totals, ranking | Q8, Q9 |
| Project #2 Warehouse & ETL (13:19) | Star schema, marts, MERGE | Q10–Q15; marts + incremental + tests |
| Python (16:10–25:55) | pandas, charts | Pull marts into pandas; Q11/Q12 charts |

## Tables (row counts verified in berka_raw)
| Table | Rows | Holds |
|---|---|---|
| trans | 1,056,320 | Every credit/debit with balance after |
| account | 4,500 | Branch district, open date, statement frequency |
| client | 5,369 | Home district, birth_number |
| disp | 5,369 | Client ↔ account, OWNER or DISPONENT (bridge) |
| loan | 682 | Amount, duration, payments, status |
| permanent_order | 6,471 | Standing orders |
| card | 892 | junior / classic / gold, issue date (links via disp) |
| district | 77 | Demographics, columns A1–A16 |

## Code translations (→ seeds)
| Column | Czech | English |
|---|---|---|
| trans.type | PRIJEM / VYDAJ | Credit / Withdrawal |
| trans.operation | VKLAD | Cash credit |
| trans.operation | VYBER | Cash withdrawal |
| trans.operation | VYBER KARTOU | Card withdrawal |
| trans.operation | PREVOD Z UCTU | Collection from another bank |
| trans.operation | PREVOD NA UCET | Remittance to another bank |
| k_symbol | POJISTNE / SIPO / LEASING / UVER | Insurance / Household / Leasing / Loan payment |
| k_symbol | SLUZBY / UROK / SANKC. UROK / DUCHOD | Statement fee / Interest / Overdraft penalty interest / Pension |
| account.frequency | POPLATEK MESICNE / POPLATEK TYDNE / POPLATEK PO OBRATU | Monthly / Weekly / After each transaction |
| loan.status | A / B / C / D | Finished OK / Finished defaulted / Running OK / Running in debt |

## district columns
A1 district_id · A2 district_name · A3 region · A4 population · A5 municipalities_under_500 · A6 municipalities_500_1999 ·
A7 municipalities_2000_9999 · A8 municipalities_over_10000 · A9 num_cities · A10 urban_ratio_pct · A11 avg_salary ·
A12 unemployment_rate_1995 · A13 unemployment_rate_1996 · A14 entrepreneurs_per_1000 · A15 crimes_1995 · A16 crimes_1996
