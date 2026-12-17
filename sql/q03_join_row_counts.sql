-- Q3: row counts for account, account joined to disp, and owners only. BigQuery, on berka_staging.
-- The join with disp has more rows than account because some accounts have a second person with access.
-- Keeping owners only gives 4500 rows, the same as account, so each account has exactly one owner.
SELECT
  'account' AS step,
  COUNT(*) AS number_of_accounts
FROM
  `berka-bank-de.berka_staging.stg_berka__account`
UNION ALL
SELECT
  'account_all_people' AS step,
  COUNT(disp.account_id) AS number_of_accounts
FROM
  `berka-bank-de.berka_staging.stg_berka__account` account
LEFT JOIN
  `berka-bank-de.berka_staging.stg_berka__disp` disp
  ON
    account.account_id = disp.account_id
UNION ALL
SELECT
  'account_owners' AS step,
  COUNT(disp.account_id) AS number_of_accounts
FROM
  `berka-bank-de.berka_staging.stg_berka__account` account
LEFT JOIN
  `berka-bank-de.berka_staging.stg_berka__disp` disp
  ON
    account.account_id = disp.account_id
    AND disp.disposition_type = 'OWNER'
