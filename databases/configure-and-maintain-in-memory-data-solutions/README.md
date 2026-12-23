# Task 18: In-memory cache (AWS ElastiCache Redis)

Provisions a single-node AWS ElastiCache Redis replication group (`cache.t3.micro`) in a private subnet with TLS in transit, at-rest encryption, an auth token generated into AWS Secrets Manager (never stored in Git), and `snapshot_retention_limit = 0`. Access is restricted to an SSM-only bastion security group on port `6379`.

## Connection string (token redacted)

```text
rediss://:<AUTH_TOKEN>@<PRIMARY_ENDPOINT>:6379
```

## Build, run, and verify

```bash
export AWS_PROFILE=support-agent AWS_REGION=eu-central-1
export TF_DATA_DIR=~/.local/share/nebo-state/p5-18
terraform init
terraform validate
terraform apply -state="$TF_DATA_DIR.tfstate"
```

Over an SSM session on the bastion (token pulled from Secrets Manager):

```bash
redis-cli --tls -h <PRIMARY_ENDPOINT> -p 6379 -a "$REDIS_TOKEN" PING
redis-cli --tls -h <PRIMARY_ENDPOINT> -p 6379 -a "$REDIS_TOKEN" SET session:1 ok EX 300
redis-cli --tls -h <PRIMARY_ENDPOINT> -p 6379 -a "$REDIS_TOKEN" GET session:1
redis-cli --tls -h <PRIMARY_ENDPOINT> -p 6379 -a "$REDIS_TOKEN" TTL session:1
redis-cli --tls -h <PRIMARY_ENDPOINT> -p 6379 -a "$REDIS_TOKEN" INCR counter:1
redis-cli --tls -h <PRIMARY_ENDPOINT> -p 6379 -a "$REDIS_TOKEN" DEL counter:1
redis-cli --tls -h <PRIMARY_ENDPOINT> -p 6379 -a "$REDIS_TOKEN" INFO server
```

## Use cases, operations, and lab scope

- **Use cases:** session storage with TTL, short-lived API response caching, and atomic counters (`INCR`).
- **Lab scope:** `snapshot_retention_limit = 0` disables RDB snapshots for fast, low-cost teardown (`cache.t3.micro` has no free tier), and no custom CloudWatch dashboard/alarms are attached to the cluster in this minimal stack.

## Cleanup

Tear down right after capture (`cache.t3.micro` has no free tier):

```bash
terraform destroy -auto-approve -state="$TF_DATA_DIR.tfstate"
```

## Outcome Artifacts checklist

- Replication group and security group configuration: [main.tf](main.tf), [evidence/redis-config.png](evidence/redis-config.png)
- TLS + auth token Redis CLI test output (`PING`, `SET`, `GET`, `TTL`, `INFO`): [evidence/redis-test.png](evidence/redis-test.png)
- Short README documenting architecture, encryption, auth, and teardown: this file
