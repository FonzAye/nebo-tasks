variable "aws_region" {
  type    = string
  default = "eu-central-1"
}

variable "function_name" {
  type    = string
  default = "nebo-endpoint-monitor"
}

variable "endpoints_param_name" {
  type    = string
  default = "/nebo-task3/endpoints"
}

variable "endpoints" {
  type    = list(string)
  default = ["https://example.com", "https://aws.amazon.com"]
}

variable "metric_namespace" {
  type    = string
  default = "Nebo/ServerlessMonitor"
}

variable "schedule_expression" {
  type    = string
  default = "rate(1 minute)"
}

variable "alarm_email" {
  type    = string
  default = ""
}
