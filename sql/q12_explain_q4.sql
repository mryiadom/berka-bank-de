-- Q12: EXPLAIN ANALYZE on Q4, before and after an index. Postgres, on the raw schema.
-- date is a YYMMDD integer; all dates are 19xx, so ordering by the number is ordering by date.
-- Run with: docker exec -i berka-postgres psql -U berka -d berka < sql/q12_explain_q4.sql
-- The first line drops the index, so every run measures "before" and "after" again.
DROP INDEX IF EXISTS raw.idx_trans_account_latest;
ANALYZE raw.trans;

\echo '=== A. window function, no index'
EXPLAIN ANALYZE
SELECT account_id, balance
FROM (
  SELECT account_id, balance,
         ROW_NUMBER() OVER (PARTITION BY account_id ORDER BY date DESC, trans_id DESC) AS rn
  FROM raw.trans
) latest
WHERE rn = 1
ORDER BY balance DESC
LIMIT 10;

\echo '=== B. DISTINCT ON, no index'
EXPLAIN ANALYZE
SELECT account_id, balance
FROM (
  SELECT DISTINCT ON (account_id) account_id, balance
  FROM raw.trans
  ORDER BY account_id, date DESC, trans_id DESC
) latest
ORDER BY balance DESC
LIMIT 10;

CREATE INDEX idx_trans_account_latest ON raw.trans (account_id, date DESC, trans_id DESC);
ANALYZE raw.trans;

\echo '=== C. window function, with index'
EXPLAIN ANALYZE
SELECT account_id, balance
FROM (
  SELECT account_id, balance,
         ROW_NUMBER() OVER (PARTITION BY account_id ORDER BY date DESC, trans_id DESC) AS rn
  FROM raw.trans
) latest
WHERE rn = 1
ORDER BY balance DESC
LIMIT 10;

\echo '=== D. DISTINCT ON, with index'
EXPLAIN ANALYZE
SELECT account_id, balance
FROM (
  SELECT DISTINCT ON (account_id) account_id, balance
  FROM raw.trans
  ORDER BY account_id, date DESC, trans_id DESC
) latest
ORDER BY balance DESC
LIMIT 10;
