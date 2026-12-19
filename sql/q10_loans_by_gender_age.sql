-- Q10: average loan amount by gender and age band at the time of the loan. BigQuery, on berka_staging.
-- Staging already decodes birth_number into birth_date and gender.
-- The borrower is taken to be the account OWNER.
WITH
  loans AS (
    SELECT
      client.gender,
      loan.loan_amount,
      -- DATE_DIFF counts year boundaries, so take 1 off if the birthday has not happened yet
      DATE_DIFF(loan.loan_date, client.birth_date, YEAR)
        - IF(FORMAT_DATE('%m%d', loan.loan_date) < FORMAT_DATE('%m%d', client.birth_date), 1, 0)
        AS age_at_loan
    FROM `berka-bank-de.berka_staging.stg_berka__loan` loan
    JOIN `berka-bank-de.berka_staging.stg_berka__disp` disp
      ON disp.account_id = loan.account_id AND disp.disposition_type = 'OWNER'
    JOIN `berka-bank-de.berka_staging.stg_berka__client` client
      ON client.client_id = disp.client_id
  )
SELECT
  gender,
  CASE
    WHEN age_at_loan < 30 THEN 'Under 30'
    WHEN age_at_loan < 45 THEN '30-44'
    WHEN age_at_loan < 60 THEN '45-59'
    ELSE '60+'
  END AS age_band,
  COUNT(*) AS loans,
  ROUND(AVG(loan_amount)) AS avg_loan_czk
FROM loans
GROUP BY gender, age_band
ORDER BY gender, MIN(age_at_loan)
