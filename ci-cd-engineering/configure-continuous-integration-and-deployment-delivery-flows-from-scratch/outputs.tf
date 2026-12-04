output "vpc_id" {
  value = aws_vpc.main.id
}

output "instance_ids" {
  value = { for k, v in aws_instance.app : k => v.id }
}

output "public_ips" {
  value = { for k, v in aws_instance.app : k => v.public_ip }
}
