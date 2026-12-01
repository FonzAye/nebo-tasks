output "ami_id" {
  value = data.aws_ami.nginx.id
}

output "vpc_ids" {
  value = module.network.vpc_ids_by_name
}

output "public_ips" {
  value = module.vms.public_ips
}
