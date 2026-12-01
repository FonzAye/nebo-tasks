variable "vms" {}

variable "sg_ids_by_name" {}

variable "subnets" {}

variable "tg_arns_by_name" {}

variable "ami_override" {
  type    = string
  default = null
}

variable "ssh_public_key_path" {
  type    = string
  default = "~/.ssh/nebo_task1.pub"
}
