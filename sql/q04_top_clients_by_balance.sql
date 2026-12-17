-- Q4: the 10 clients with the highest current balance. BigQuery, on berka_staging.
-- Assumption (same-day tie): the data has no time of day. Where an account has several
-- transactions on its last day, the one with the highest transaction_id is used.
-- transaction_id is not guaranteed to be in time order, so that balance may not be
-- the true closing balance.
SELECT
  trans.account_id,
  disp.client_id,
  trans.transaction_date,
  trans.balance_after
FROM
  `berka-bank-de.berka_staging.stg_berka__trans` trans
LEFT JOIN
  `berka-bank-de.berka_staging.stg_berka__disp` disp
  ON
    trans.account_id = disp.account_id
    AND disp.disposition_type = 'OWNER'
QUALIFY
  ROW_NUMBER()
    OVER (
      PARTITION BY trans.account_id
      ORDER BY trans.transaction_date DESC, trans.transaction_id DESC
    )
  = 1
ORDER BY trans.balance_after DESC
LIMIT 10
