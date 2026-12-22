variable "aws_region" {
  type    = string
  default = "eu-central-1"
}

variable "deletion_protection" {
  type    = bool
  default = true
}

variable "expires" {
  type    = string
  default = "2026-12-23"
}
