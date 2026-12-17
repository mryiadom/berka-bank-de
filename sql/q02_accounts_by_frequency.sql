-- Q2: accounts per statement frequency, English labels, largest first. BigQuery, on berka_staging.
SELECT
  CASE
    WHEN statement_frequency_code = 'POPLATEK MESICNE' THEN 'Monthly Issuance'
    WHEN statement_frequency_code = 'POPLATEK PO OBRATU'
      THEN 'Issuance After Transaction'
    WHEN statement_frequency_code = 'POPLATEK TYDNE' THEN 'Weekly Issuance'
    ELSE 'Unknown'
    END AS statement_frequency_english,
  COUNT(*) AS accounts
FROM
  `berka-bank-de.berka_staging.stg_berka__account`
GROUP BY
  ALL
ORDER BY
  accounts DESC
