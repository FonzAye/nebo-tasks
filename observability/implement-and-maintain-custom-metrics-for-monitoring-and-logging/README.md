# Task 19: Custom metrics and structured logging (CloudWatch)

Publishes structured JSON logs to `/nebo/p6-19/app`, extracts an `ErrorCount` metric with a CloudWatch Logs metric filter, emits custom application metrics (`RequestCount`, `LatencyMs`, `QueueDepth`) under `NeboP619/App` using `boto3`, and visualizes them on a CloudWatch dashboard (`nebo-p6-19-overview`).

## Build, run, and verify

```bash
export AWS_PROFILE=support-agent AWS_REGION=eu-central-1
export TF_DATA_DIR=~/.local/share/nebo-state/p6-19
terraform init
terraform validate
terraform apply -state="$TF_DATA_DIR.tfstate"
python3 scripts/emit_metrics.py --events 12
```

## Cleanup

```bash
terraform destroy -state="$TF_DATA_DIR.tfstate"
```

Note: `/nebo/p6-19/app` (7-day retention) is kept temporarily so Task 25 can run Logs Insights queries against real logs, then destroyed at Phase 7 end.

## Outcome Artifacts checklist

- Custom metric emitter and structured logging code: [scripts/emit_metrics.py](scripts/emit_metrics.py)
- CloudWatch log group, metric filter, and dashboard IaC: [main.tf](main.tf)
- Verified metrics and log events output: [evidence/metrics-and-logs.png](evidence/metrics-and-logs.png)
- CloudWatch dashboard config and widget view: [evidence/dashboard-config.png](evidence/dashboard-config.png)
- Short README documenting namespace, dimensions, retention, and verification: this file
