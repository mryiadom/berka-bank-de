-- Q1: monthly transaction count, money in and money out (CZK). BigQuery, on berka_staging.
-- var_in_czk is a check: it should be 0 in every month.
WITH
  base AS (
    SELECT
      *,
      CASE
        WHEN transaction_type_code = 'PRIJEM' THEN amount
        ELSE 0
        END AS credit,
      CASE
        WHEN transaction_type_code IN ('VYDAJ', 'VYBER') THEN amount
        ELSE 0
        END AS withdrawal
    FROM
      `berka-bank-de.berka_staging.stg_berka__trans`
  ),
  transactions AS (
    SELECT
      DATE_TRUNC(transaction_date, MONTH) AS trans_month,
      COUNT(*) AS transactions,
      ROUND(SUM(credit), 2) AS money_in_czk,
      ROUND(SUM(withdrawal), 2) AS money_out_czk,
      ROUND(SUM(amount), 2) AS total_amount_czk
    FROM
      base
    GROUP BY
      ALL
  )
SELECT
  *,
  ROUND(total_amount_czk - (money_in_czk + money_out_czk), 2) AS var_in_czk
FROM
  transactions
ORDER BY
  trans_month ASC
