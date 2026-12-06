# Scheduled Lambda endpoint monitor

Python 3.12 Lambda (`nebo-endpoint-monitor`, `128 MB`, `15s` timeout) triggered every minute by EventBridge (`rate(1 minute)`). Target URLs come from SSM Parameter Store (`/nebo-task3/endpoints`) and are checked concurrently; results go to CloudWatch Logs (`/aws/lambda/nebo-endpoint-monitor`) and custom metrics under `Nebo/ServerlessMonitor`.

CloudWatch alarms watch `AWS/Lambda Errors > 0`, `Nebo/ServerlessMonitor EndpointsUnhealthy > 0`, and SQS DLQ depth `> 0` (`Maximum` over `300s`), all routed to an SNS topic (`nebo-endpoint-monitor-alerts`). `alarm_email` is intentionally left empty in this lab so no unconfirmed email subscription is created; pass `-var alarm_email=you@example.com` to subscribe. Failed async invocations retry once and fall back to `nebo-endpoint-monitor-dlq`. The IAM role is scoped to the specific log group, SSM parameter, DLQ, and metric namespace.

```bash
python3 -m unittest discover -s tests
terraform init
terraform validate
terraform apply
aws lambda invoke --function-name nebo-endpoint-monitor /tmp/lambda-out.json
aws logs tail /aws/lambda/nebo-endpoint-monitor --since 5m
terraform destroy
```

Function code and tests: [lambda_function.py](python/lambda_function.py), [test_lambda.py](tests/test_lambda.py).

Terraform runs under the local AWS CLI profile; console screenshots are captured under a read-only federated session. Evidence in `evidence/`:
- [t3-01-general-config.png](evidence/t3-01-general-config.png): Lambda runtime, memory, and timeout settings
- [t3-02-eventbridge-rule.png](evidence/t3-02-eventbridge-rule.png): EventBridge `rate(1 minute)` schedule rule
- [t3-03-iam-policy.png](evidence/t3-03-iam-policy.png): least-privilege IAM policy JSON
- [t3-04-unit-tests.png](evidence/t3-04-unit-tests.png): `unittest` suite output
- [t3-05-invoke-and-dlq.png](evidence/t3-05-invoke-and-dlq.png): `aws lambda invoke` and SQS DLQ `receive-message`
- [t3-06-cloudwatch-logs.png](evidence/t3-06-cloudwatch-logs.png): CloudWatch Logs structured JSON output
- [t3-07-alarms.png](evidence/t3-07-alarms.png): CloudWatch alarms for errors, unhealthy endpoints, and DLQ
- [t3-08-lambda-metrics.png](evidence/t3-08-lambda-metrics.png): AWS/Lambda invocations and duration metrics
- [t3-09-custom-metrics.png](evidence/t3-09-custom-metrics.png): custom `Nebo/ServerlessMonitor` metrics
- [t3-10-config-top.png](evidence/t3-10-config-top.png): Lambda overview and trigger wiring
- [t3-11-eventbridge-target.png](evidence/t3-11-eventbridge-target.png): EventBridge target and DLQ configuration
- [t3-12-restore-and-green.png](evidence/t3-12-restore-and-green.png): SSM restore and green recovery check
