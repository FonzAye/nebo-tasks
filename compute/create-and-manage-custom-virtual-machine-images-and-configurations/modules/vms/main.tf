locals {
  vms = { for vm in var.vms : vm.name => vm }
}

resource "aws_key_pair" "ssh_key" {
  key_name   = "nebo-task1-key"
  public_key = file(pathexpand(var.ssh_public_key_path))
}

resource "aws_instance" "vm" {
  for_each = local.vms

  ami                         = var.ami_override
  instance_type               = each.value.instance_type
  subnet_id                   = var.subnets[each.value.subnet]
  associate_public_ip_address = true
  vpc_security_group_ids      = [for sg_name in each.value.security_groups : var.sg_ids_by_name[sg_name]]
  key_name                    = aws_key_pair.ssh_key.key_name

  tags = {
    Name = each.value.name
  }
}
