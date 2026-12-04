output "vpc_id" {
  value = aws_vpc.main.id
}

output "instance_ids" {
  value = { for k, v in aws_instance.app : k => v.id }
}

output "public_ips" {
  value = { for k, v in aws_instance.app : k => v.public_ip }
}

output "ci_deploy_access_key_id" {
  value     = aws_iam_access_key.ci_deploy.id
  sensitive = true
}

output "ci_deploy_secret_access_key" {
  value     = aws_iam_access_key.ci_deploy.secret
  sensitive = true
}
