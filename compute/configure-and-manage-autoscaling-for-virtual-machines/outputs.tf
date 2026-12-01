output "ami_id" {
  value = data.aws_ami.nginx.id
}

output "vpc_ids" {
  value = module.network.vpc_ids_by_name
}

output "asg_names" {
  value = module.autoscaling_groups.asg_names
}
