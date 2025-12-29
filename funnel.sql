-- Conversion funnel: signup → activation → paid
-- Fix: original LATERAL join returned duplicates when users had multiple events per stage

WITH funnel_stages AS (
  SELECT
    user_id,
    MAX(CASE WHEN event_type = 'signup'   THEN occurred_at END) AS signed_up_at,
    MAX(CASE WHEN event_type = 'login'    THEN occurred_at END) AS activated_at,
    MAX(CASE WHEN event_type = 'purchase' THEN occurred_at END) AS converted_at
  FROM events
  GROUP BY user_id
),
funnel AS (
  SELECT
    COUNT(*)                                                         AS total_signups,
    COUNT(*) FILTER (WHERE activated_at IS NOT NULL)                 AS activated,
    COUNT(*) FILTER (WHERE converted_at IS NOT NULL)                 AS converted,
    COUNT(*) FILTER (WHERE activated_at IS NOT NULL
                       AND converted_at > activated_at)              AS converted_after_activation
  FROM funnel_stages
  WHERE signed_up_at IS NOT NULL
)
SELECT
  total_signups,
  activated,
  converted,
  converted_after_activation,
  round(activated::numeric            / NULLIF(total_signups, 0) * 100, 1) AS activation_rate_pct,
  round(converted_after_activation::numeric / NULLIF(activated, 0) * 100, 1) AS conversion_rate_pct
FROM funnel;
