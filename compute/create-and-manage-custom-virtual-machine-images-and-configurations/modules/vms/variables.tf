variable "vms" {}

variable "sg_ids_by_name" {}

variable "subnets" {}

variable "ami_override" {
  type = string
}

variable "key_name" {
  type    = string
  default = "nebo-task1-key"
}

variable "ssh_public_key_path" {
  type    = string
  default = "~/.ssh/nebo_task1.pub"
}
