-- Category breakdown with running totals and % of total
WITH category_totals AS (
  SELECT
    COALESCE(tc.name, 'Uncategorized') AS category,
    SUM(ABS(t.amount_cents))           AS total_cents,
    COUNT(*)                           AS count
  FROM tesote_transactions t
  LEFT JOIN transaction_categories tc ON t.category_id = tc.id
  WHERE t.workspace_id = :workspace_id
    AND t.occurred_at BETWEEN :from_date AND :to_date
  GROUP BY 1
),
with_pct AS (
  SELECT
    category,
    total_cents,
    count,
    ROUND(100.0 * total_cents / SUM(total_cents) OVER (), 2) AS pct_of_total,
    SUM(total_cents) OVER (ORDER BY total_cents DESC) AS running_total
  FROM category_totals
)
SELECT * FROM with_pct ORDER BY total_cents DESC;
