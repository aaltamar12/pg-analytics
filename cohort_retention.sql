-- Monthly cohort retention analysis
-- For each signup cohort, measure % of users active in months 1-6 after signup

WITH cohorts AS (
  -- Identify each user's cohort (month of first event)
  SELECT
    user_id,
    date_trunc('month', MIN(occurred_at)) AS cohort_month
  FROM events
  WHERE event_type = 'signup'
  GROUP BY user_id
),
activity AS (
  -- All months where each user had any activity
  SELECT DISTINCT
    user_id,
    date_trunc('month', occurred_at) AS active_month
  FROM events
),
cohort_activity AS (
  SELECT
    c.cohort_month,
    a.active_month,
    COUNT(DISTINCT c.user_id) AS active_users,
    -- months since cohort signup (0 = signup month)
    EXTRACT(MONTH FROM age(a.active_month, c.cohort_month))::int AS months_since_signup
  FROM cohorts c
  JOIN activity a USING (user_id)
  WHERE a.active_month >= c.cohort_month
  GROUP BY c.cohort_month, a.active_month
),
cohort_sizes AS (
  SELECT cohort_month, COUNT(*) AS cohort_size
  FROM cohorts
  GROUP BY cohort_month
)
SELECT
  ca.cohort_month,
  cs.cohort_size,
  ca.months_since_signup,
  ca.active_users,
  round(ca.active_users::numeric / cs.cohort_size * 100, 1) AS retention_pct
FROM cohort_activity ca
JOIN cohort_sizes cs USING (cohort_month)
WHERE ca.months_since_signup BETWEEN 0 AND 6
ORDER BY ca.cohort_month, ca.months_since_signup;
