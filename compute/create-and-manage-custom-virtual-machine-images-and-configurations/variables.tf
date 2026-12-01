variable "instance_type" {
  type    = string
  default = "t3.micro"
}

variable "allowed_cidr" {
  type = string
}

variable "ssh_public_key_path" {
  type    = string
  default = "~/.ssh/nebo_task1.pub"
}
