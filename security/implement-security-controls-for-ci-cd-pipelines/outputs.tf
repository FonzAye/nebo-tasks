output "oidc_dev_role_arn" {
  value = aws_iam_role.ci_dev.arn
}

output "oidc_prod_role_arn" {
  value = aws_iam_role.ci_prod.arn
}

output "secret_arn" {
  value = aws_secretsmanager_secret.resend.arn
}
