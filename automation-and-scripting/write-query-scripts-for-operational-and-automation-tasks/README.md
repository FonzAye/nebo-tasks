# Task 25: Operational query scripts (SQL + CloudWatch Logs Insights)

Queries live structured JSON logs in `/nebo/p6-19/app` via CloudWatch Logs Insights (`query_logs.py`, with `--minutes` validation, `--query`, `--output`, and boto3 error handling). The SQL output in `evidence/sql-query.png` was captured interactively against a local PostgreSQL 16 container seeded from Task 16's [seed.sql](../../databases/configure-and-maintain-sql-based-database-solutions/seed.sql).

## Usage

```bash
python3 query_logs.py --log-group /nebo/p6-19/app --minutes 120 --output json
```

SQL check (interactive `psql` against temporary `postgres:16-alpine`):

```sql
SELECT s.name, d.env, d.version
FROM services s JOIN deployments d ON d.service_id = s.id
WHERE d.env = 'prod' ORDER BY d.deployed_at DESC;
```

## Outcome Artifacts checklist

- CloudWatch Logs Insights query script: [query_logs.py](query_logs.py)
- Parameterized SQL query execution output: [evidence/sql-query.png](evidence/sql-query.png)
- CloudWatch Logs Insights real query results: [evidence/logs-insights.png](evidence/logs-insights.png)
- Short README documenting queries and sources: this file
