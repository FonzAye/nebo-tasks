output "public_ips" {
  value = { for k, vm in aws_instance.vm : k => vm.public_ip }
}
