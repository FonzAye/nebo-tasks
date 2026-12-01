# Scheduled Lambda endpoint monitor

Deploys a Python 3.12 AWS Lambda (`nebo-endpoint-monitor`, `128 MB`, `15s` timeout) triggered every minute by EventBridge (`rate(1 minute)`). It reads target URLs from SSM Parameter Store (`/nebo-task3/endpoints`), checks HTTP status and latency, logs structured JSON to CloudWatch Logs (`/aws/lambda/nebo-endpoint-monitor`), and emits custom metrics (`EndpointsChecked`, `EndpointHealthy`, `EndpointLatencyMs`) under `Nebo/ServerlessMonitor`.

Failed async invocations retry once and route to an SQS dead-letter queue (`nebo-endpoint-monitor-dlq`). A CloudWatch alarm (`nebo-endpoint-monitor-errors`) watches `AWS/Lambda` `Errors > 0`.

## Permissions

The execution role is scoped to:
- `logs:CreateLogStream`, `logs:PutLogEvents` on `/aws/lambda/nebo-endpoint-monitor:*`
- `ssm:GetParameter` on `/nebo-task3/endpoints`
- `cloudwatch:PutMetricData` conditioned on namespace `Nebo/ServerlessMonitor`
- `sqs:SendMessage` on `nebo-endpoint-monitor-dlq`

## Deploy, test, and clean up

```bash
terraform init
terraform validate
terraform apply
aws lambda invoke --function-name nebo-endpoint-monitor /tmp/lambda-out.json
aws logs tail /aws/lambda/nebo-endpoint-monitor --since 5m
terraform destroy
```

## Evidence

Captured outputs (account IDs replaced with `123456789012`) are in `evidence/`:
- `plan.txt`: `terraform plan -no-color`
- `lambda.txt`: function config, EventBridge rule, inline IAM policy, and `lambda invoke` response
- `logs.txt`: CloudWatch log events from manual and scheduled runs
- `metrics.txt`: `EndpointLatencyMs` and `EndpointsChecked` datapoints from `Nebo/ServerlessMonitor`
