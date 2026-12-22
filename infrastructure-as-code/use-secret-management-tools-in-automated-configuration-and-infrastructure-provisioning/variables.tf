variable "aws_region" {
  type    = string
  default = "eu-central-1"
}

variable "expires" {
  type    = string
  default = "2026-12-23"
}

variable "secret_names" {
  type    = set(string)
  default = ["db-credentials", "api-key", "ssh-key"]
}

variable "read_secret_values" {
  type    = bool
  default = false
}
