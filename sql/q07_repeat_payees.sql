-- Q7: % of money sent by transfer that goes to payees the same account has paid at least twice.
-- BigQuery, on berka_staging.
-- Payee = partner_bank + partner_account. Rows with no payee are excluded, because PARTITION BY
-- would group the NULLs together and make them look like a repeat payee.
-- Result: 99.99%. It looks high but is real: of 208,282 transfers only 15 were one-offs,
-- as these are almost all regular payments.
WITH
  transfers AS (
    SELECT
      account_id,
      amount,
      partner_bank,
      partner_account
    FROM
      `berka-bank-de.berka_staging.stg_berka__trans`
    WHERE
      operation_code = 'PREVOD NA UCET'
      AND partner_bank IS NOT NULL
      AND partner_account IS NOT NULL
  ),
  counted AS (
    SELECT
      *,
      COUNT(*)
        OVER (PARTITION BY account_id, partner_bank, partner_account) AS times_paid
    FROM
      transfers
  )
SELECT
  ROUND(
    SAFE_DIVIDE(
      SUM(CASE WHEN times_paid >= 2 THEN amount ELSE 0 END),
      SUM(amount)
    ) * 100, 2) AS repeat_share_pct
FROM
  counted
