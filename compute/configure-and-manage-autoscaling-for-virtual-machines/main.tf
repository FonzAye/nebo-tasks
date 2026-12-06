terraform {
  required_version = ">= 1.6"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.75"
    }
  }
}

variable "aws_region" {
  type    = string
  default = "eu-central-1"
}

provider "aws" {
  region = var.aws_region
}

data "aws_ami" "nginx" {
  most_recent = true
  owners      = ["self"]

  filter {
    name   = "name"
    values = [local.config.ami_prefix]
  }

  filter {
    name   = "state"
    values = ["available"]
  }
}

module "network" {
  source = "./modules/network"

  vpcs = local.config.network
}

module "security_groups" {
  source = "./modules/security-groups"

  security_groups  = local.config.security_groups
  networks_by_name = local.networks_by_name
  vpc_ids_by_name  = module.network.vpc_ids_by_name
}

module "autoscaling_groups" {
  source = "./modules/autoscaling-groups"

  asgs                = local.config.asgs
  ami_id              = data.aws_ami.nginx.id
  subnets             = module.network.subnets
  sg_ids_by_name      = module.security_groups.sg_ids_by_name
  ssh_public_key_path = var.ssh_public_key_path
}
