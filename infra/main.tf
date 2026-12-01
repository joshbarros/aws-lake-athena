terraform {
  required_providers {
    aws = { source = "hashicorp/aws", version = "~> 5.0" }
  }
}

provider "aws" {
  region = var.region
}

variable "region" { default = "us-east-1" }
variable "bucket" { default = "" }

data "aws_caller_identity" "me" {}

locals {
  bucket = var.bucket == "" ? "portfolio-aws-${data.aws_caller_identity.me.account_id}-lake" : var.bucket
}

resource "aws_s3_bucket" "lake" {
  bucket = local.bucket
}

resource "aws_s3_bucket_versioning" "lake" {
  bucket = aws_s3_bucket.lake.id
  versioning_configuration { status = "Enabled" }
}

resource "aws_s3_bucket_public_access_block" "lake" {
  bucket                  = aws_s3_bucket.lake.id
  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

resource "aws_glue_catalog_database" "portfolio" {
  name = "portfolio"
}

resource "aws_athena_workgroup" "portfolio" {
  name = "portfolio"

  configuration {
    result_configuration {
      output_location = "s3://${aws_s3_bucket.lake.bucket}/athena-results/"
    }
  }
}

output "bucket" { value = aws_s3_bucket.lake.bucket }
