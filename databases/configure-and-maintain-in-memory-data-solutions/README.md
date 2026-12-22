# Task 18: In-memory cache (AWS ElastiCache Redis)

Provisions a single-node AWS ElastiCache Redis replication group (`cache.t3.micro`) in a private subnet with TLS in transit, at-rest encryption, an auth token generated into AWS Secrets Manager (never stored in Git), and `snapshot_retention_limit = 0`. Access is restricted to an SSM-only bastion security group on port `6379`.

## Build, run, and verify

```bash
export AWS_PROFILE=support-agent AWS_REGION=eu-central-1
export TF_DATA_DIR=~/.local/share/nebo-state/p5-18
terraform init
terraform validate
terraform apply -state="$TF_DATA_DIR.tfstate"
# Test PING, SET, GET, EXPIRE, TTL, and INFO over TLS via SSM bastion
```

## Cleanup

Tear down right after capture (`cache.t3.micro` has no free tier):

```bash
terraform destroy -auto-approve -state="$TF_DATA_DIR.tfstate"
```

## Outcome Artifacts checklist

- Replication group and security group configuration: [main.tf](main.tf), [evidence/redis-config.png](evidence/redis-config.png)
- TLS + auth token Redis CLI test output (`PING`, `SET`, `GET`, `TTL`, `INFO`): [evidence/redis-test.png](evidence/redis-test.png)
- Short README documenting architecture, encryption, auth, and teardown: this file
