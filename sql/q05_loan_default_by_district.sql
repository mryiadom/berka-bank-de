-- Q5: default rate by district, for districts with 10 or more loans. BigQuery, on berka_staging.
-- A loan is bad if its status is B (finished, unpaid) or D (running, in debt).
-- District: a loan belongs to an account, so the loan's district is the district on that account.
-- Route: loan -> account (account_id) -> district (district_id). Row count stays 682 after the joins.
-- HAVING keeps districts with at least 10 loans, because a rate based on a few loans is not reliable.
-- Even so, districts with only 10 to 15 loans can swing a lot on one extra bad loan.
WITH
  base AS (
    SELECT
      loan.*,
      account.district_id,
      district.district_name,
      district.region,
    FROM
      `berka-bank-de.berka_staging.stg_berka__loan` loan
    LEFT JOIN
      `berka-bank-de.berka_staging.stg_berka__account` account
      USING (account_id)
    LEFT JOIN
      `berka-bank-de.berka_staging.stg_berka__district` district
      USING (district_id)
  ),
  loan_ratio AS (
    SELECT
      district_name,
      COUNT(*) AS loans_given,
      COUNTIF(loan_status_code IN ('A', 'C')) good_loan,
      COUNTIF(loan_status_code IN ('B', 'D')) bad_loan,
    FROM
      base
    GROUP BY
      ALL
    HAVING
      loans_given >= 10
  )
SELECT
  *,
  ROUND(SAFE_DIVIDE(bad_loan, loans_given) * 100, 2) AS default_rate_pct
FROM
  loan_ratio
ORDER BY
  default_rate_pct DESC
