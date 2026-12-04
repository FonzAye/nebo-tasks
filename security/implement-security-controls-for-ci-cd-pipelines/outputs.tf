output "oidc_role_arn" {
  value = aws_iam_role.ci_deploy.arn
}

output "secret_arn" {
  value = aws_secretsmanager_secret.resend.arn
}
