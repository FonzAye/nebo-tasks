output "function_name" {
  value = aws_lambda_function.monitor.function_name
}

output "log_group_name" {
  value = aws_cloudwatch_log_group.lambda.name
}

output "schedule_rule_name" {
  value = aws_cloudwatch_event_rule.schedule.name
}
