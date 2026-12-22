output "kms_key_arn" {
  value = aws_kms_key.secrets.arn
}

output "kms_alias_name" {
  value = aws_kms_alias.secrets.name
}

output "secret_arns" {
  value = { for k, s in aws_secretsmanager_secret.app : k => s.arn }
}

output "reader_role_arn" {
  value = aws_iam_role.secrets_reader.arn
}

output "retrieved_version_ids" {
  value = { for k, v in data.aws_secretsmanager_secret_version.app : k => v.version_id }
}
