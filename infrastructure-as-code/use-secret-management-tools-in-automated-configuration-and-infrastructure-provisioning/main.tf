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
      Task    = "nebo-p3-10"
      Phase   = "3"
      Project = "nebo-tasks"
      Owner   = "FonzAye"
      Expires = var.expires
    }
  }
}

data "aws_caller_identity" "current" {}

data "aws_iam_policy_document" "kms_policy" {
  statement {
    sid       = "RootAdminAccess"
    actions   = ["kms:*"]
    resources = ["*"]

    principals {
      type        = "AWS"
      identifiers = ["arn:aws:iam::${data.aws_caller_identity.current.account_id}:root"]
    }
  }

  statement {
    sid       = "AllowSecretsManagerUse"
    actions   = ["kms:Encrypt", "kms:Decrypt", "kms:GenerateDataKey", "kms:DescribeKey"]
    resources = ["*"]

    principals {
      type        = "AWS"
      identifiers = [aws_iam_role.secrets_reader.arn]
    }

    condition {
      test     = "StringEquals"
      variable = "kms:ViaService"
      values   = ["secretsmanager.${var.aws_region}.amazonaws.com"]
    }
  }
}

resource "aws_kms_key" "secrets" {
  description             = "KMS key for nebo-p3-10 Secrets Manager secrets"
  deletion_window_in_days = 7
  enable_key_rotation     = true
  policy                  = data.aws_iam_policy_document.kms_policy.json
}

resource "aws_kms_alias" "secrets" {
  name          = "alias/nebo-p3-10-secrets"
  target_key_id = aws_kms_key.secrets.key_id
}

# Secret containers only; values are populated and rotated out-of-band via AWS CLI.
resource "aws_secretsmanager_secret" "app" {
  for_each = var.secret_names

  name                    = "nebo-p3-10-${each.key}"
  description             = "Managed by Task 10 (${each.key}); value set out-of-band"
  kms_key_id              = aws_kms_key.secrets.arn
  recovery_window_in_days = 0
}

data "aws_iam_policy_document" "reader_assume" {
  statement {
    actions = ["sts:AssumeRole"]

    principals {
      type        = "AWS"
      identifiers = ["arn:aws:iam::${data.aws_caller_identity.current.account_id}:root"]
    }
  }
}

resource "aws_iam_role" "secrets_reader" {
  name               = "nebo-p3-10-secrets-reader"
  assume_role_policy = data.aws_iam_policy_document.reader_assume.json
}

data "aws_iam_policy_document" "reader_policy" {
  statement {
    sid = "ReadScopedSecrets"
    actions = [
      "secretsmanager:GetSecretValue",
      "secretsmanager:DescribeSecret",
    ]
    resources = [for s in aws_secretsmanager_secret.app : s.arn]
  }

  statement {
    sid       = "DecryptScopedKey"
    actions   = ["kms:Decrypt"]
    resources = [aws_kms_key.secrets.arn]

    condition {
      test     = "StringEquals"
      variable = "kms:ViaService"
      values   = ["secretsmanager.${var.aws_region}.amazonaws.com"]
    }
  }
}

resource "aws_iam_role_policy" "secrets_reader" {
  name   = "nebo-p3-10-read-secrets"
  role   = aws_iam_role.secrets_reader.id
  policy = data.aws_iam_policy_document.reader_policy.json
}

# Retrieved during later IaC runs without outputting plaintext values.
data "aws_secretsmanager_secret_version" "app" {
  for_each = var.read_secret_values ? var.secret_names : toset([])

  secret_id = aws_secretsmanager_secret.app[each.key].id
}
