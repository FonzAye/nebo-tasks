output "kms_key_arn" {
  value = aws_kms_key.data.arn
}

output "bucket_name" {
  value = aws_s3_bucket.data.id
}

output "secret_arn" {
  value = aws_secretsmanager_secret.app_config.arn
}

output "app_reader_role_arn" {
  value = aws_iam_role.app_reader.arn
}

output "unauthorized_role_arn" {
  value = aws_iam_role.unauthorized.arn
}
