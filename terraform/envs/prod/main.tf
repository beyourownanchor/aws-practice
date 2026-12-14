terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
  }
}

# AWSプロバイダー設定
provider "aws" {
  region = var.aws_region

  default_tags {
    tags = {
        Project = var.project
        Env = var.env
    }
  }
}

