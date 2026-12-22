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

## Access patterns

- Primary key (`service` hash, `deploy_id` range): look up deployments for a single service.
- GSI (`env-index`: `env` hash, `deploy_id` range): list deployments across services by environment (`prod`, `dev`).
