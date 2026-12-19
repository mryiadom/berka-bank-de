-- Q9: how many balances are not the previous balance plus or minus the amount. BigQuery, on berka_staging.
-- PRIJEM is money in; every other type is money out. Each account's first row is skipped.
-- Result: where the order is certain, 5,296 of 406,941 rows mismatch (about 1.3%). Where it is
-- uncertain, 525,788 of 644,879 do, so most mismatches come from ordering, not bad money.
-- transaction_id is not in time order within a day, so rows where the order is certain (one row on this day and on the previous one) are shown apart.
WITH
  ordered AS (
    SELECT
      amount,
      balance_after,
      transaction_type_code,
      LAG(balance_after)
        OVER (PARTITION BY account_id ORDER BY transaction_date, transaction_id) AS previous_balance,
      transaction_date,
      account_id,
      COUNT(*) OVER (PARTITION BY account_id, transaction_date) AS rows_that_day
    FROM `berka-bank-de.berka_staging.stg_berka__trans`
  ),
  with_previous_day AS (
    SELECT
      *,
      LAG(rows_that_day)
        OVER (PARTITION BY account_id ORDER BY transaction_date) AS previous_row_day_count
    FROM ordered
  ),
  checked AS (
    SELECT
      IF(rows_that_day = 1 AND previous_row_day_count = 1,
        'order is certain', 'same-day order uncertain') AS day_type,
      -- ROUND avoids false mismatches from decimal (float) arithmetic
      ROUND(balance_after - previous_balance
        - IF(transaction_type_code = 'PRIJEM', amount, -amount), 2) != 0 AS is_mismatch
    FROM with_previous_day
    WHERE previous_balance IS NOT NULL
  )
SELECT day_type, COUNT(*) AS rows_checked, COUNTIF(is_mismatch) AS mismatches
FROM checked
GROUP BY day_type
ORDER BY day_type
