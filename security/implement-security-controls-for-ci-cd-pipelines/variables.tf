variable "aws_region" {
  type    = string
  default = "eu-central-1"
}

variable "resend_api_key" {
  type      = string
  sensitive = true
}

variable "dev_instance_id" {
  type    = string
  default = "i-0c92dd6c6b4ef831c"
}

variable "prod_instance_id" {
  type    = string
  default = "i-049010ea4dcb93a6d"
}
