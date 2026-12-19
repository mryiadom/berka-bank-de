-- Stage 2: a materialised view. Postgres, on the raw schema.
-- A view reruns its query every time. A materialised view stores the result, so it is faster
-- to read but goes stale until it is refreshed.
-- Run with: docker exec -i berka-postgres psql -U berka -d berka < sql/materialised_view.sql
CREATE MATERIALIZED VIEW IF NOT EXISTS raw.monthly_volume AS
SELECT date / 100 AS year_month,   -- integer division: 930115 becomes 9301
       COUNT(*) AS transactions,
       SUM(amount) AS total_amount   -- money in and out together; only for this demo
FROM raw.trans
GROUP BY 1;

REFRESH MATERIALIZED VIEW raw.monthly_volume;

SELECT * FROM raw.monthly_volume ORDER BY year_month LIMIT 5;
SELECT COUNT(*) AS months, SUM(transactions) AS transactions FROM raw.monthly_volume;
