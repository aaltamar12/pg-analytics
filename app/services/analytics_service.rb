class AnalyticsService
  def initialize(workspace)
    @workspace = workspace
  end

  def monthly_revenue(months: 12)
    ActiveRecord::Base.connection.exec_query(
      File.read(Rails.root.join("db/queries/monthly_revenue.sql")).gsub(":workspace_id", "'#{@workspace.id}'"),
      "MonthlyRevenue"
    ).to_a
  end

  def category_breakdown(from_date:, to_date:)
    query = File.read(Rails.root.join("db/queries/top_categories.sql"))
      .gsub(":workspace_id", "'#{@workspace.id}'")
      .gsub(":from_date", "'#{from_date.iso8601}'")
      .gsub(":to_date", "'#{to_date.iso8601}'")
    ActiveRecord::Base.connection.exec_query(query, "CategoryBreakdown").to_a
  end

  def daily_spending_heatmap(year: Date.current.year)
    ActiveRecord::Base.connection.exec_query(<<~SQL, "DailyHeatmap", [@workspace.id, year])
      SELECT
        EXTRACT(dow FROM occurred_at)::INT  AS day_of_week,
        EXTRACT(week FROM occurred_at)::INT AS week_of_year,
        SUM(ABS(amount_cents))              AS total_cents,
        COUNT(*)                            AS count
      FROM tesote_transactions
      WHERE workspace_id = $1
        AND EXTRACT(year FROM occurred_at) = $2
        AND transaction_type = 'debit'
      GROUP BY 1, 2
      ORDER BY 2, 1
    SQL
  end
end
