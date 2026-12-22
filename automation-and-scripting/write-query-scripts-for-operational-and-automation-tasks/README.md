# Task 25: Operational query scripts (SQL + CloudWatch Logs Insights)

Runs parameterized SQL queries against a local PostgreSQL 16 container seeded from Task 16's [seed.sql](../../databases/configure-and-maintain-sql-based-database-solutions/seed.sql), and queries live structured JSON logs in `/nebo/p6-19/app` via CloudWatch Logs Insights.

## Usage

```bash
python3 query_logs.py --log-group /nebo/p6-19/app --minutes 120
```

## Outcome Artifacts checklist

- CloudWatch Logs Insights query script: [query_logs.py](query_logs.py)
- Parameterized SQL query execution output: [evidence/sql-query.png](evidence/sql-query.png)
- CloudWatch Logs Insights real query results: [evidence/logs-insights.png](evidence/logs-insights.png)
- Short README documenting queries and sources: this file
