-- Workspace cohort retention analysis
WITH cohorts AS (
  SELECT
    workspace_id,
    DATE_TRUNC('month', MIN(occurred_at))::DATE AS cohort_month
  FROM tesote_transactions
  GROUP BY workspace_id
),
activity AS (
  SELECT
    t.workspace_id,
    DATE_TRUNC('month', t.occurred_at)::DATE                     AS active_month,
    c.cohort_month,
    EXTRACT(MONTH FROM AGE(DATE_TRUNC('month', t.occurred_at), c.cohort_month))::INT AS months_since_start
  FROM tesote_transactions t
  INNER JOIN cohorts c USING (workspace_id)
)
SELECT
  cohort_month,
  COUNT(DISTINCT workspace_id) FILTER (WHERE months_since_start = 0)  AS month_0,
  COUNT(DISTINCT workspace_id) FILTER (WHERE months_since_start = 1)  AS month_1,
  COUNT(DISTINCT workspace_id) FILTER (WHERE months_since_start = 3)  AS month_3,
  COUNT(DISTINCT workspace_id) FILTER (WHERE months_since_start = 6)  AS month_6,
  COUNT(DISTINCT workspace_id) FILTER (WHERE months_since_start = 12) AS month_12
FROM activity
GROUP BY cohort_month
ORDER BY cohort_month;
