output "vpc_ids_by_name" {
  value = { for name, vpc in aws_vpc.terraform : name => vpc.id }
}

output "subnets" {
  value = { for name, subnet in aws_subnet.subnets : name => subnet.id }
}

output "public_subnets" {
  value = {
    for name, subnet in aws_subnet.subnets :
    name => subnet.id
    if can(regex("public", name))
  }
}
