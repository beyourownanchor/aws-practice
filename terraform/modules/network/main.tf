terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
  }
}

# VPC
resource "aws_vpc" "prod_vpc" {
  cidr_block           = var.vpc_cidr
  enable_dns_support   = true
  enable_dns_hostnames = true
  tags = {
    Name = "${var.env}-${var.prefix}-vpc"
  }
}

# Subnet
resource "aws_subnet" "prod_subnet" {
  for_each = { for subnet in var.subnet_map_list : subnet.name => subnet }

  vpc_id            = aws_vpc.prod_vpc.id
  availability_zone = each.value.az
  cidr_block        = each.value.cidr
  tags = {
    Name = each.value.name
  }
}