output "ami_id" {
  value = data.aws_ami.nginx.id
}

output "public_ip" {
  value = aws_instance.web.public_ip
}
