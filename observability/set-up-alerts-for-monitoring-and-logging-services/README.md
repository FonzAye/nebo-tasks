# Task 20: CloudWatch alerts and notifications

Configures four CloudWatch alarms over the `NeboP620/App` namespace (two static threshold alarms, one anomaly detection alarm, and one composite alarm), routing notifications to an SNS topic (`nebo-p6-20-alerts`) with auto-confirmed SQS and Lambda relay subscriptions (no manual email confirmation click required).

## Alert definitions and severity

| Alarm | Type | Condition | Severity | Escalation |
|---|---|---|---|---|
| `nebo-p6-20-composite-degraded` | Composite | `high-latency` AND `high-errors` | SEV1 | Page on-call immediately |
| `nebo-p6-20-high-errors` | Static | `ErrorCount >= 3` (1m) | SEV2 | Check `/nebo/p6-19/app` error logs |
| `nebo-p6-20-high-latency` | Static | `LatencyMs > 250` ms (1m) | SEV3 | Inspect DB/upstream latency |
| `nebo-p6-20-latency-anomaly` | Anomaly | `LatencyMs` outside `2σ` band | SEV3 | Review recent deploy and traffic |

## Runbook (abbreviated)

1. Confirm alert scope via CloudWatch alarm history and `/nebo/p6-19/app` Logs Insights.
2. If triggered right after a deploy, roll back the service via `p2-04-deploy-prod.yml`.
3. Suppress planned maintenance notifications by disabling alarm actions during the maintenance window (`aws cloudwatch disable-alarm-actions`).

## Build, run, and verify

```bash
export AWS_PROFILE=support-agent AWS_REGION=eu-central-1
export TF_DATA_DIR=~/.local/share/nebo-state/p6-20
terraform init
terraform validate
terraform apply -state="$TF_DATA_DIR.tfstate"
# Push real normal -> spike -> normal datapoints, inspect alarm history, SQS, and Lambda logs
```

## Cleanup

```bash
terraform destroy -auto-approve -state="$TF_DATA_DIR.tfstate"
```

## Outcome Artifacts checklist

- Alert rule configurations showing conditions and thresholds: [main.tf](main.tf), [evidence/alarms-config.png](evidence/alarms-config.png)
- Screenshots of triggered alerts: [evidence/alarm-history.png](evidence/alarm-history.png)
- Notification examples (email, Slack, PagerDuty): [evidence/notifications.png](evidence/notifications.png) (SNS -> SQS JSON payload and Lambda relay structured log)
- Alert testing results (triggered manually or via condition): [evidence/alarm-history.png](evidence/alarm-history.png)
- Alert dashboard showing active/resolved alerts: [evidence/alarms-config.png](evidence/alarms-config.png)
- Documentation of alert severity levels and escalation: this file
- Runbooks linked to alerts: this file (alarm descriptions reference this README)
- Short README documenting: alerting strategy, alert definitions, notification channels, and on-call procedures: this file
