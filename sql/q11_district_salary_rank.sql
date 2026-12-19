-- Q11: districts ranked by average salary within each region. BigQuery, on berka_staging.
-- On a tie RANK skips numbers (1, 1, 3) and DENSE_RANK does not (1, 1, 2).
-- No two districts in a region have the same salary here, so the two columns match.
SELECT
  region,
  district_name,
  avg_salary,
  RANK() OVER (PARTITION BY region ORDER BY avg_salary DESC) AS salary_rank,
  DENSE_RANK() OVER (PARTITION BY region ORDER BY avg_salary DESC) AS salary_dense_rank
FROM `berka-bank-de.berka_staging.stg_berka__district`
ORDER BY region, salary_rank
