packer {
  required_plugins {
    amazon = {
      version = ">= 1.2.8"
      source  = "github.com/hashicorp/amazon"
    }
    ansible = {
      version = ">= 1.1.0"
      source  = "github.com/hashicorp/ansible"
    }
  }
}

variable "app_version" {
  type    = string
  default = "v1"
}

variable "instance_type" {
  type    = string
  default = "t3.micro"
}

variable "source_ami_name" {
  type    = string
  default = "al2023-ami-2023.*-kernel-*-x86_64"
}

variable "source_ami_owner" {
  type    = string
  default = "137112412989"
}

variable "region" {
  type    = string
  default = "eu-central-1"
}

source "amazon-ebs" "nginx" {
  region                                    = var.region
  instance_type                             = var.instance_type
  ami_name                                  = "packer-nginx-${var.app_version}-{{timestamp}}"
  ssh_username                              = "ec2-user"
  encrypt_boot                              = true
  temporary_security_group_source_public_ip = true

  source_ami_filter {
    filters = {
      name                = var.source_ami_name
      root-device-type    = "ebs"
      virtualization-type = "hvm"
    }
    owners      = [var.source_ami_owner]
    most_recent = true
  }

  tags = {
    Name       = "packer-nginx-${var.app_version}"
    AppVersion = var.app_version
  }
}

build {
  name    = "nginx-ami"
  sources = ["source.amazon-ebs.nginx"]

  provisioner "ansible" {
    playbook_file = "ansible/packer.yml"
    use_proxy     = false
    ansible_env_vars = [
      "ANSIBLE_CONFIG=ansible/ansible.cfg",
      "ANSIBLE_HOST_KEY_CHECKING=False"
    ]
    extra_arguments = [
      "-e", "app_version=${var.app_version}",
      "-e", "ansible_python_interpreter=/usr/bin/python3"
    ]
  }
}
