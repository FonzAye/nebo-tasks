variable "allowed_cidr" {
  type = string
}

variable "ssh_public_key_path" {
  type    = string
  default = "~/.ssh/nebo_task1.pub"
}
