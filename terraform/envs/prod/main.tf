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
      Env     = var.env
    }
  }
}

# networkモジュール呼び出し
module "network" {
  source = "../../modules/network"

  env             = var.env
  prefix          = var.prefix
  vpc_cidr        = var.vpc_cidr
  subnet_map_list = var.subnet_map_list
  az_suffixes     = var.az_suffixes
  aws_region      = var.aws_region

}

# securityモジュールの呼び出し
module "security" {
  source = "../../modules/security"

  vpc_id                  = module.network.vpc_id
  subnet_ids              = module.network.subnet_ids
  sg_names                = var.sg_names
  sg_ingress_rule_for_alb = var.sg_ingress_rule_for_alb
  sg_to_sg_rules          = var.sg_to_sg_rules
  sg_egress_rule_for_cidr = var.sg_egress_rule_for_cidr

}