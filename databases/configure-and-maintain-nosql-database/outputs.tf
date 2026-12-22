output "table_name" {
  value = aws_dynamodb_table.deployments.name
}

output "table_arn" {
  value = aws_dynamodb_table.deployments.arn
}
