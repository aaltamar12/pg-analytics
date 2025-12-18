-- 7-day and 30-day moving averages of daily spending
SELECT
  day,
  daily_total,
  ROUND(AVG(daily_total) OVER (ORDER BY day ROWS BETWEEN 6 PRECEDING AND CURRENT ROW)) AS ma_7d,
  ROUND(AVG(daily_total) OVER (ORDER BY day ROWS BETWEEN 29 PRECEDING AND CURRENT ROW)) AS ma_30d
FROM (
  SELECT
    DATE_TRUNC('day', occurred_at)::DATE AS day,
    SUM(ABS(amount_cents)) AS daily_total
  FROM tesote_transactions
  WHERE workspace_id = :workspace_id
    AND occurred_at >= NOW() - INTERVAL '90 days'
  GROUP BY 1
) daily
ORDER BY day;
