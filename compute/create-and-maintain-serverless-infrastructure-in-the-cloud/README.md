# Scheduled Lambda endpoint monitor

Python 3.12 Lambda (`nebo-endpoint-monitor`, `128 MB`, `15s` timeout) triggered every minute by EventBridge (`rate(1 minute)`). Target URLs come from SSM Parameter Store (`/nebo-task3/endpoints`) and are checked concurrently; results go to CloudWatch Logs (`/aws/lambda/nebo-endpoint-monitor`) and custom metrics under `Nebo/ServerlessMonitor`.

CloudWatch alarms watch `AWS/Lambda Errors > 0`, `Nebo/ServerlessMonitor EndpointsUnhealthy > 0`, and SQS DLQ depth `> 0`, all routed to an SNS topic (`nebo-endpoint-monitor-alerts`; pass `-var alarm_email=you@example.com` or subscribe manually). Failed async invocations retry once and fall back to `nebo-endpoint-monitor-dlq`. The IAM role is scoped to the specific log group, SSM parameter, DLQ, and metric namespace.

```bash
python3 -m unittest discover -s tests
terraform init
terraform validate
terraform apply
aws lambda invoke --function-name nebo-endpoint-monitor /tmp/lambda-out.json
aws logs tail /aws/lambda/nebo-endpoint-monitor --since 5m
terraform destroy
```

Logs, plan output, IAM policy, and CloudWatch metrics from the run are in `evidence/` (account IDs replaced with `123456789012`).
