locals {
  vms = { for vm in var.vms : vm.name => vm }
}

resource "aws_key_pair" "ssh_key" {
  key_name   = "nebo-task1-key"
  public_key = file(pathexpand(var.ssh_public_key_path))
}

resource "aws_instance" "vm" {
  for_each = local.vms

  ami                         = each.value.ami == "auto" ? var.ami_override : each.value.ami
  instance_type               = each.value.instance_type
  subnet_id                   = var.subnets[each.value.subnet]
  associate_public_ip_address = true
  vpc_security_group_ids      = [for sg_name in each.value.security_groups : var.sg_ids_by_name[sg_name]]
  key_name                    = aws_key_pair.ssh_key.key_name

  tags = {
    Name = each.value.name
  }
}

resource "aws_lb_target_group_attachment" "this" {
  for_each = { for vm in var.vms : vm.name => vm if vm.target_group != "" }

  target_group_arn = var.tg_arns_by_name[each.value.target_group]
  target_id        = aws_instance.vm[each.value.name].id
  port             = each.value.port
}
