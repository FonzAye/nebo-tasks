terraform {
  required_version = ">= 1.6.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
    archive = {
      source  = "hashicorp/archive"
      version = "~> 2.4"
    }
  }
}

provider "aws" {
  region = var.aws_region

  default_tags {
    tags = {
      Task    = "nebo-p6-20"
      Phase   = "6"
      Project = "nebo-tasks"
      Owner   = "FonzAye"
      Expires = var.expires
    }
  }
}

resource "aws_sns_topic" "alerts" {
  name = "nebo-p6-20-alerts"
}

resource "aws_sqs_queue" "alerts" {
  name                      = "nebo-p6-20-alerts-queue"
  message_retention_seconds = 3600
}

data "aws_iam_policy_document" "sqs_policy" {
  statement {
    actions   = ["sqs:SendMessage"]
    resources = [aws_sqs_queue.alerts.arn]

    principals {
      type        = "Service"
      identifiers = ["sns.amazonaws.com"]
    }

    condition {
      test     = "ArnEquals"
      variable = "aws:SourceArn"
      values   = [aws_sns_topic.alerts.arn]
    }
  }
}

resource "aws_sqs_queue_policy" "alerts" {
  queue_url = aws_sqs_queue.alerts.id
  policy    = data.aws_iam_policy_document.sqs_policy.json
}

resource "aws_sns_topic_subscription" "sqs" {
  topic_arn = aws_sns_topic.alerts.arn
  protocol  = "sqs"
  endpoint  = aws_sqs_queue.alerts.arn
}

data "archive_file" "relay" {
  type        = "zip"
  source_file = "${path.module}/lambda/relay.py"
  output_path = "${path.module}/build/relay.zip"
}

data "aws_iam_policy_document" "lambda_assume" {
  statement {
    actions = ["sts:AssumeRole"]

    principals {
      type        = "Service"
      identifiers = ["lambda.amazonaws.com"]
    }
  }
}

resource "aws_iam_role" "relay" {
  name               = "nebo-p6-20-relay-role"
  assume_role_policy = data.aws_iam_policy_document.lambda_assume.json
}

resource "aws_iam_role_policy_attachment" "relay_logs" {
  role       = aws_iam_role.relay.name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AWSLambdaBasicExecutionRole"
}

resource "aws_cloudwatch_log_group" "relay" {
  name              = "/aws/lambda/nebo-p6-20-alert-relay"
  retention_in_days = 1
}

resource "aws_lambda_function" "relay" {
  function_name    = "nebo-p6-20-alert-relay"
  role             = aws_iam_role.relay.arn
  runtime          = "python3.12"
  handler          = "relay.handler"
  filename         = data.archive_file.relay.output_path
  source_code_hash = data.archive_file.relay.output_base64sha256
  depends_on       = [aws_cloudwatch_log_group.relay]
}

resource "aws_lambda_permission" "sns" {
  statement_id  = "AllowSNSInvoke"
  action        = "lambda:InvokeFunction"
  function_name = aws_lambda_function.relay.function_name
  principal     = "sns.amazonaws.com"
  source_arn    = aws_sns_topic.alerts.arn
}

resource "aws_sns_topic_subscription" "lambda" {
  topic_arn = aws_sns_topic.alerts.arn
  protocol  = "lambda"
  endpoint  = aws_lambda_function.relay.arn
}

resource "aws_cloudwatch_metric_alarm" "high_latency" {
  alarm_name          = "nebo-p6-20-high-latency"
  alarm_description   = "SEV3: LatencyMs > 250ms. Runbook: observability/set-up-alerts-for-monitoring-and-logging-services/README.md"
  namespace           = "NeboP620/App"
  metric_name         = "LatencyMs"
  dimensions          = { Service = "menu-api" }
  statistic           = "Average"
  period              = 60
  evaluation_periods  = 1
  comparison_operator = "GreaterThanThreshold"
  threshold           = 250
  treat_missing_data  = "notBreaching"
  alarm_actions       = [aws_sns_topic.alerts.arn]
  ok_actions          = [aws_sns_topic.alerts.arn]
}

resource "aws_cloudwatch_metric_alarm" "high_errors" {
  alarm_name          = "nebo-p6-20-high-errors"
  alarm_description   = "SEV2: ErrorCount >= 3. Runbook: observability/set-up-alerts-for-monitoring-and-logging-services/README.md"
  namespace           = "NeboP620/App"
  metric_name         = "ErrorCount"
  dimensions          = { Service = "menu-api" }
  statistic           = "Sum"
  period              = 60
  evaluation_periods  = 1
  comparison_operator = "GreaterThanOrEqualToThreshold"
  threshold           = 3
  treat_missing_data  = "notBreaching"
  alarm_actions       = [aws_sns_topic.alerts.arn]
  ok_actions          = [aws_sns_topic.alerts.arn]
}

resource "aws_cloudwatch_metric_alarm" "latency_anomaly" {
  alarm_name          = "nebo-p6-20-latency-anomaly"
  alarm_description   = "SEV3: LatencyMs anomaly outside 2-sigma band. Runbook: observability/set-up-alerts-for-monitoring-and-logging-services/README.md"
  comparison_operator = "GreaterThanUpperThreshold"
  evaluation_periods  = 1
  threshold_metric_id = "ad1"
  treat_missing_data  = "notBreaching"
  alarm_actions       = [aws_sns_topic.alerts.arn]

  metric_query {
    id          = "m1"
    return_data = true

    metric {
      namespace   = "NeboP620/App"
      metric_name = "LatencyMs"
      period      = 60
      stat        = "Average"
      dimensions  = { Service = "menu-api" }
    }
  }

  metric_query {
    id          = "ad1"
    expression  = "ANOMALY_DETECTION_BAND(m1, 2)"
    label       = "LatencyMs (expected)"
    return_data = true
  }
}

resource "aws_cloudwatch_composite_alarm" "degraded" {
  alarm_name        = "nebo-p6-20-composite-degraded"
  alarm_description = "SEV1: High latency AND high errors. Runbook: observability/set-up-alerts-for-monitoring-and-logging-services/README.md"
  alarm_rule        = "ALARM(${aws_cloudwatch_metric_alarm.high_latency.alarm_name}) AND ALARM(${aws_cloudwatch_metric_alarm.high_errors.alarm_name})"
  alarm_actions     = [aws_sns_topic.alerts.arn]
  ok_actions        = [aws_sns_topic.alerts.arn]
}
