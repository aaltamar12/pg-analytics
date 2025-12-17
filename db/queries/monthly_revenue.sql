-- Monthly revenue trend with YoY comparison
WITH monthly AS (
  SELECT
    DATE_TRUNC('month', occurred_at)::DATE AS month,
    SUM(amount_cents)                      AS revenue_cents,
    COUNT(*)                               AS transaction_count
  FROM tesote_transactions
  WHERE workspace_id = :workspace_id
    AND transaction_type = 'credit'
    AND status = 'posted'
    AND occurred_at >= NOW() - INTERVAL '25 months'
  GROUP BY 1
),
with_yoy AS (
  SELECT
    m.month,
    m.revenue_cents,
    m.transaction_count,
    LAG(m.revenue_cents, 12) OVER (ORDER BY m.month) AS prev_year_cents,
    ROUND(
      (m.revenue_cents::NUMERIC / NULLIF(LAG(m.revenue_cents, 12) OVER (ORDER BY m.month), 0) - 1) * 100,
      2
    ) AS yoy_change_pct
  FROM monthly m
)
SELECT *
FROM with_yoy
ORDER BY month DESC
LIMIT 13;
