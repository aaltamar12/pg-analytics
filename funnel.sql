-- Conversion funnel: signup → activation → first_payment → retention
WITH steps AS (
  SELECT user_id,
    MAX(CASE WHEN event = 'signup'        THEN 1 END) s1,
    MAX(CASE WHEN event = 'activated'     THEN 1 END) s2,
    MAX(CASE WHEN event = 'first_payment' THEN 1 END) s3,
    MAX(CASE WHEN event = 'day30_active'  THEN 1 END) s4
  FROM events GROUP BY user_id
)
SELECT
  COUNT(*) FILTER (WHERE s1=1) AS signups,
  COUNT(*) FILTER (WHERE s2=1) AS activated,
  COUNT(*) FILTER (WHERE s3=1) AS paying,
  COUNT(*) FILTER (WHERE s4=1) AS retained,
  ROUND(COUNT(*) FILTER (WHERE s4=1)::numeric / NULLIF(COUNT(*) FILTER (WHERE s1=1),0)*100,2) AS overall_rate
FROM steps;
