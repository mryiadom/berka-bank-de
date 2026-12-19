-- Q6: districts whose transaction volume fell from 1996 to 1997 and again to 1998. BigQuery, on berka_staging.
-- Volume = number of transactions.
-- A district has two chances to fall. HAVING COUNT(*) = 2 keeps only those that fell both times.
-- Result: no rows. No district fell in both years.
WITH
  base AS (
    SELECT
      district.district_name,
      EXTRACT(YEAR FROM transaction_date) AS trans_year,
      COUNT(*) AS transaction_volume
    FROM
      `berka-bank-de.berka_staging.stg_berka__trans` trans
    LEFT JOIN
      `berka-bank-de.berka_staging.stg_berka__account` account
      USING (account_id)
    LEFT JOIN
      `berka-bank-de.berka_staging.stg_berka__district` district
      USING (district_id)
    WHERE
      EXTRACT(YEAR FROM transaction_date) IN (1996, 1997, 1998)
    GROUP BY
      ALL
  ),
  with_previous AS (
    SELECT
      district_name,
      trans_year,
      transaction_volume,
      LAG(transaction_volume)
        OVER (PARTITION BY district_name ORDER BY trans_year) AS previous_volume
    FROM
      base
  )
SELECT
  district_name
FROM
  with_previous
WHERE
  transaction_volume < previous_volume
GROUP BY
  district_name
HAVING
  COUNT(*) = 2
