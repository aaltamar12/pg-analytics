# pg-analytics

PostgreSQL analytics query patterns — window functions, cohort analysis, funnel metrics.

## Patterns demonstrated

- Monthly revenue with year-over-year growth (`LAG` window function)
- Category percentage breakdown (`SUM(...) OVER (PARTITION BY ...)`)
- Cohort retention analysis (signup → 30/60/90-day activity)
- Conversion funnel from event log (signup → activation → paid)
- 7-day and 30-day moving averages

## How to run

```bash
# Prerequisites: PostgreSQL 15+
psql -U postgres -f db/schema.sql
psql -U postgres -f sample_data.sql
psql -U postgres -f funnel.sql
psql -U postgres -f moving_avg.sql
psql -U postgres -f cohort_retention.sql
```

## Files

| File | Purpose |
|------|---------|
| `funnel.sql` | Signup → activation → paid conversion funnel |
| `moving_avg.sql` | 7d/30d moving averages with window frames |
| `cohort_retention.sql` | Monthly cohort retention grid |
| `sample_data.sql` | Event log + transaction seed data |
