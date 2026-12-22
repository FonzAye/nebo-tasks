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
      Task    = "nebo-p5-17"
      Phase   = "5"
      Project = "nebo-tasks"
      Owner   = "FonzAye"
      Expires = var.expires
    }
  }
}

resource "aws_dynamodb_table" "deployments" {
  name                        = "nebo-p5-17-deployments"
  billing_mode                = "PROVISIONED"
  read_capacity               = 25
  write_capacity              = 25
  hash_key                    = "service"
  range_key                   = "deploy_id"
  deletion_protection_enabled = var.deletion_protection

  attribute {
    name = "service"
    type = "S"
  }

  attribute {
    name = "deploy_id"
    type = "S"
  }

  attribute {
    name = "env"
    type = "S"
  }

  global_secondary_index {
    name            = "env-index"
    hash_key        = "env"
    range_key       = "deploy_id"
    projection_type = "ALL"
    read_capacity   = 5
    write_capacity  = 5
  }

  point_in_time_recovery {
    enabled = true
  }

  ttl {
    attribute_name = "expires_at"
    enabled        = true
  }

  server_side_encryption {
    enabled = true
  }
}
