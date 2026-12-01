variable "asgs" {}

variable "ami_id" {
  type = string
}

variable "subnets" {}

variable "sg_ids_by_name" {}

variable "key_name" {
  type    = string
  default = "nebo-task2-key"
}

variable "ssh_public_key_path" {
  type    = string
  default = "~/.ssh/id_ed25519.pub"
}
