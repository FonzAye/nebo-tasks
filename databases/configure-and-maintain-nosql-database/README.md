# Task 17: NoSQL database (AWS DynamoDB)

Provisions an AWS DynamoDB table (`nebo-p5-17-deployments`) on free-tier provisioned capacity (`25 RCU / 25 WCU`) with server-side encryption, Point-in-Time Recovery (PITR), TTL (`expires_at`), deletion protection, and a Global Secondary Index (`env-index`).

## Build, run, and verify

```bash
export AWS_PROFILE=support-agent AWS_REGION=eu-central-1
export TF_DATA_DIR=~/.local/share/nebo-state/p5-17
terraform init
terraform validate
terraform apply -state="$TF_DATA_DIR.tfstate"
./scripts/test_dynamodb.sh
```

## Cleanup

Disable deletion protection before destroying:

```bash
terraform apply -auto-approve -var="deletion_protection=false" -state="$TF_DATA_DIR.tfstate"
terraform destroy -auto-approve -state="$TF_DATA_DIR.tfstate"
```

## Outcome Artifacts checklist

- Table definition and index configuration: [main.tf](main.tf), [evidence/table-config.png](evidence/table-config.png)
- PITR and TTL verification: [evidence/pitr-ttl.png](evidence/pitr-ttl.png)
- CRUD, query, and GSI query output: [evidence/crud-queries.png](evidence/crud-queries.png)
- Short README documenting schema, capacity mode, backups, and access patterns: this file

## Connection and lab scope

- Endpoint: `https://dynamodb.eu-central-1.amazonaws.com` (SigV4 + TLS; no static database password).
- Example CLI call: `aws dynamodb query --table-name nebo-p5-17-deployments --region eu-central-1 --key-condition-expression "service = :s" --expression-attribute-values '{":s":{"S":"menu-api"}}'`.
- Free-tier note: provisioned `25 RCU / 25 WCU` stays within the AWS Always Free tier (on-demand bills per request).
- Lab scope: no dedicated application IAM principal or VPC endpoint is added in this minimal stack; `scripts/test_dynamodb.sh` runs under the active AWS CLI profile.

## Access patterns and data model

- Primary key (`service` hash, `deploy_id` range): high-cardinality service prefix avoids hot partitions and supports ordered history lookups per service.
- GSI (`env-index`: `env` hash, `deploy_id` range): lists deployments across services by environment (`prod`, `dev`).
