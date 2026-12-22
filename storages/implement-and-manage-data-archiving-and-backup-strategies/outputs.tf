output "bucket_name" {
  value = aws_s3_bucket.archive.id
}

output "bucket_arn" {
  value = aws_s3_bucket.archive.arn
}

output "ebs_volume_id" {
  value = aws_ebs_volume.data.id
}

output "ebs_volume_arn" {
  value = aws_ebs_volume.data.arn
}

output "backup_vault_name" {
  value = aws_backup_vault.main.name
}

output "backup_role_arn" {
  value = aws_iam_role.backup.arn
}

output "backup_plan_id" {
  value = aws_backup_plan.daily.id
}

output "sns_topic_arn" {
  value = aws_sns_topic.backup_alerts.arn
}
