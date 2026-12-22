# Task 16: SQL database on AWS RDS (PostgreSQL)

Provisions a private, encrypted AWS RDS PostgreSQL instance (`db.t3.micro`) across a 2-AZ private subnet group with TLS enforced (`rds.force_ssl = 1`), master password managed by AWS Secrets Manager, and an SSM-only bastion (`nebo-p5-16-bastion`, no inbound SSH or public DB port). Creates a least-privilege `app_user`, loads sample data, runs `JOIN` queries, and exports `seed.sql` via `pg_dump`.

## Connection string (password redacted)

```text
postgresql://app_user:<PASSWORD>@<RDS_ENDPOINT>:5432/appdb?sslmode=require
```

## Build, run, and verify

```bash
export AWS_PROFILE=support-agent AWS_REGION=eu-central-1
export TF_DATA_DIR=~/.local/share/nebo-state/p5-16
terraform init
terraform validate
terraform apply -state="$TF_DATA_DIR.tfstate"
# Run SQL setup, least-privilege user creation, JOIN query, and pg_dump via SSM bastion
```

## Cleanup

```bash
terraform destroy -state="$TF_DATA_DIR.tfstate"
```

## Outcome Artifacts checklist

- Screenshots of provisioned database showing configuration: [evidence/rds-config.png](evidence/rds-config.png)
- Network configuration showing restricted access: [main.tf](main.tf), [evidence/rds-network.png](evidence/rds-network.png)
- SQL commands showing user creation with specific permissions: [evidence/sql-users-and-queries.png](evidence/sql-users-and-queries.png)
- Terminal output of successful remote connection: [evidence/sql-users-and-queries.png](evidence/sql-users-and-queries.png)
- SQL query results demonstrating joins and data retrieval: [evidence/sql-users-and-queries.png](evidence/sql-users-and-queries.png)
- Sample connection string (password redacted): this file
- Database export file (.sql, .bacpac, or dump file): [seed.sql](seed.sql)
- Screenshots showing data in database client tool: [evidence/sql-users-and-queries.png](evidence/sql-users-and-queries.png) (`psql` client output)
- Short README documenting: database architecture, user permissions model, connection details, and sample queries: this file

## Permissions model

- Admin user (`postgres`): master password managed by AWS Secrets Manager (`manage_master_user_password = true`); used only for schema/role administration.
- Application user (`app_user`): `CONNECT` on `appdb`, `USAGE` on schema `public`, `SELECT, INSERT, UPDATE, DELETE` on application tables, no `SUPERUSER` or `CREATEDB`.
