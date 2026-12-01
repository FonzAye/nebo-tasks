output "ami_id" {
  value = data.aws_ami.nginx.id
}

output "vpc_id" {
  value = module.network.vpc_ids_by_name["tf-vpc"]
}

output "public_ip" {
  value = module.vms.public_ips["web"]
}
