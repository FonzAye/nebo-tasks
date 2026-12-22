terraform {
  required_version = ">= 1.6.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

provider "aws" {
  region = var.aws_region

  default_tags {
    tags = {
      Task    = "nebo-p6-19"
      Phase   = "6"
      Project = "nebo-tasks"
      Owner   = "FonzAye"
      Expires = var.expires
    }
  }
}

resource "aws_cloudwatch_log_group" "app" {
  name              = "/nebo/p6-19/app"
  retention_in_days = 7
}

resource "aws_cloudwatch_log_metric_filter" "errors" {
  name           = "nebo-p6-19-error-count"
  pattern        = "{ $.level = \"ERROR\" }"
  log_group_name = aws_cloudwatch_log_group.app.name

  metric_transformation {
    name          = "ErrorCount"
    namespace     = "NeboP619/App"
    value         = "1"
    default_value = "0"
  }
}

resource "aws_cloudwatch_dashboard" "overview" {
  dashboard_name = "nebo-p6-19-overview"

  dashboard_body = jsonencode({
    widgets = [
      {
        type   = "metric"
        x      = 0
        y      = 0
        width  = 12
        height = 6
        properties = {
          title  = "RequestCount and ErrorCount"
          region = var.aws_region
          stat   = "Sum"
          period = 60
          metrics = [
            ["NeboP619/App", "RequestCount", "Service", "menu-api", "Env", "prod"],
            ["NeboP619/App", "ErrorCount"],
          ]
        }
      },
      {
        type   = "metric"
        x      = 12
        y      = 0
        width  = 12
        height = 6
        properties = {
          title  = "LatencyMs (Average)"
          region = var.aws_region
          stat   = "Average"
          period = 60
          metrics = [
            ["NeboP619/App", "LatencyMs", "Service", "menu-api", "Env", "prod"],
          ]
        }
      },
    ]
  })
}
