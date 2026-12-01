output "ami_id" {
  value = data.aws_ami.nginx.id
}

output "vpc_id" {
  value = module.network.vpc_ids_by_name[local.config.network[0].name]
}

output "public_ip" {
  value = module.vms.public_ips[local.config.vms[0].name]
}
