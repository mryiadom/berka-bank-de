-- Stage 2: a transaction with ROLLBACK. Postgres, on the raw schema.
-- A transaction makes changes all happen or none happen. ROLLBACK undoes them; COMMIT keeps them.
-- Run with: docker exec -i berka-postgres psql -U berka -d berka < sql/transaction_rollback.sql
\echo '=== before'
SELECT * FROM raw.account WHERE account_id = 1;

BEGIN;
UPDATE raw.account SET frequency = 'TEST' WHERE account_id = 1;
\echo '=== inside the transaction'
SELECT * FROM raw.account WHERE account_id = 1;
ROLLBACK;

\echo '=== after rollback'
SELECT * FROM raw.account WHERE account_id = 1;
