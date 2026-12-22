output "vpc_a_id" {
  value = aws_vpc.a.id
}

output "vpc_b_id" {
  value = aws_vpc.b.id
}

output "peering_id" {
  value = aws_vpc_peering_connection.ab.id
}

output "probe_a_id" {
  value = aws_instance.a.id
}

output "probe_b_id" {
  value = aws_instance.b.id
}

output "probe_a_private_ip" {
  value = aws_instance.a.private_ip
}

output "probe_b_private_ip" {
  value = aws_instance.b.private_ip
}

output "flow_log_group" {
  value = aws_cloudwatch_log_group.flow.name
}
