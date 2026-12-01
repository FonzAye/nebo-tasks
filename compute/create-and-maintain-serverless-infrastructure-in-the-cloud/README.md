# Scheduled Lambda endpoint monitor

Python 3.12 Lambda (`nebo-endpoint-monitor`, `128 MB`, `15s` timeout) triggered every minute by EventBridge (`rate(1 minute)`). Target URLs come from SSM Parameter Store (`/nebo-task3/endpoints`) and are checked concurrently; results go to CloudWatch Logs (`/aws/lambda/nebo-endpoint-monitor`) and custom metrics under `Nebo/ServerlessMonitor`.

CloudWatch alarms watch `AWS/Lambda Errors > 0` and `Nebo/ServerlessMonitor EndpointsUnhealthy > 0`, both routed to an SNS topic (`nebo-endpoint-monitor-alerts`). Failed async invocations retry once and fall back to an SQS DLQ (`nebo-endpoint-monitor-dlq`). The IAM role is scoped to the specific log group, SSM parameter, DLQ, and metric namespace.

```bash
terraform init
terraform validate
terraform apply
aws lambda invoke --function-name nebo-endpoint-monitor /tmp/lambda-out.json
aws logs tail /aws/lambda/nebo-endpoint-monitor --since 5m
terraform destroy
```

Logs, plan output, IAM policy, and CloudWatch metrics from the run are in `evidence/` (account IDs replaced with `123456789012`).
