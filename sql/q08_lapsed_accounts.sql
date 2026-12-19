-- Q8: accounts with no customer activity in the last 6 months of the data. BigQuery, on berka_staging.
-- UROK (interest) and SLUZBY (fees) are posted by the bank, so they do not count as activity.
-- IS DISTINCT FROM keeps rows where purpose_code is NULL; a plain <> would silently drop them.
WITH
  activity AS (
    SELECT account_id, MAX(transaction_date) AS last_active
    FROM `berka-bank-de.berka_staging.stg_berka__trans`
    WHERE purpose_code IS DISTINCT FROM 'UROK'
      AND purpose_code IS DISTINCT FROM 'SLUZBY'
    GROUP BY account_id
  ),
  data_end AS (
    SELECT MAX(transaction_date) AS end_date
    FROM `berka-bank-de.berka_staging.stg_berka__trans`
  )
SELECT account.account_id, activity.last_active
FROM `berka-bank-de.berka_staging.stg_berka__account` account
LEFT JOIN activity USING (account_id)
CROSS JOIN data_end
-- IS NULL catches accounts with no customer activity at all
WHERE activity.last_active IS NULL
  OR activity.last_active < DATE_SUB(data_end.end_date, INTERVAL 6 MONTH)
ORDER BY activity.last_active
