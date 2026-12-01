locals {
  vpcs = { for vpc in var.vpcs : vpc.name => vpc }

  subnets = {
    for subnet in flatten([
      for vpc in var.vpcs : [
        for subnet in vpc.subnets : merge(subnet, {
          vpc_name = vpc.name
        })
      ]
    ]) : subnet.name => subnet
  }

  public_subnets = {
    for name, subnet in local.subnets :
    name => subnet
    if can(regex("public", name))
  }

  private_subnets = {
    for name, subnet in local.subnets :
    name => subnet
    if can(regex("private", name))
  }
}

resource "aws_vpc" "terraform" {
  for_each = local.vpcs

  enable_dns_hostnames = true
  enable_dns_support   = true
  cidr_block           = each.value.vpc_cidr_block

  tags = {
    Name = each.value.name
  }
}

resource "aws_internet_gateway" "gw" {
  for_each = local.vpcs

  vpc_id = aws_vpc.terraform[each.key].id

  tags = {
    Name = "${each.value.name}-igw"
  }
}

resource "aws_eip" "nat" {
  for_each = length(local.private_subnets) > 0 && var.create_nat_gateway ? local.vpcs : {}

  domain = "vpc"

  tags = {
    Name = "${each.value.name}-eip"
  }

  depends_on = [aws_internet_gateway.gw]
}

resource "aws_nat_gateway" "nt" {
  for_each = length(local.private_subnets) > 0 && var.create_nat_gateway ? local.vpcs : {}

  allocation_id = aws_eip.nat[each.key].id
  subnet_id     = aws_subnet.subnets[keys(local.public_subnets)[0]].id
  depends_on    = [aws_internet_gateway.gw]

  tags = {
    Name = "${each.value.name}-nat-gateway"
  }
}

resource "aws_subnet" "subnets" {
  for_each = local.subnets

  vpc_id                  = aws_vpc.terraform[each.value.vpc_name].id
  cidr_block              = each.value.cidr_block
  availability_zone       = each.value.availability_zone
  map_public_ip_on_launch = can(regex("public", each.value.name))

  tags = {
    Name = each.value.name
  }
}

resource "aws_route_table" "public" {
  for_each = local.vpcs

  vpc_id = aws_vpc.terraform[each.key].id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.gw[each.key].id
  }

  tags = {
    Name = "${each.value.name}-public-rt"
  }
}

resource "aws_route_table_association" "public" {
  for_each = local.public_subnets

  subnet_id      = aws_subnet.subnets[each.key].id
  route_table_id = aws_route_table.public[each.value.vpc_name].id
}
