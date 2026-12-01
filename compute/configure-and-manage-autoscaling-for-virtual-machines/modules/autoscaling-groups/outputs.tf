output "asg_names" {
  value = { for k, g in aws_autoscaling_group.this : k => g.name }
}
