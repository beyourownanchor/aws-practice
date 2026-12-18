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

# IGW
resource "aws_internet_gateway" "prod_igw" {
  vpc_id = aws_vpc.prod_vpc.id

  tags = {
    Name = "${var.env}-${var.prefix}-igw"
  }

}

# EIP
resource "aws_eip" "prod_eip" {
  for_each = var.az_suffixes
  domain   = "vpc"

  tags = {
    Name = "eip-${each.value}"
  }

}

# NAT Gateway
resource "aws_nat_gateway" "prod_nat" {
  for_each          = var.az_suffixes
  allocation_id     = aws_eip.prod_eip[each.value].id
  subnet_id         = aws_subnet.prod_subnet["${var.env}-public-${each.value}"].id
  connectivity_type = "public"

  tags = {
    Name = "${var.env}-public-nat-${each.value}"
  }

  depends_on = [aws_internet_gateway.prod_igw]

}

# Public Route Table
resource "aws_route_table" "public_rt_prod" {
  vpc_id = aws_vpc.prod_vpc.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.prod_igw.id
  }

  tags = {
    Name = "public-rt-${var.env}"
  }

}

# App Route Table
resource "aws_route_table" "app_rt_prod" {
  for_each = var.az_suffixes
  vpc_id   = aws_vpc.prod_vpc.id

  route {
    cidr_block     = "0.0.0.0/0"
    nat_gateway_id = aws_nat_gateway.prod_nat[each.value].id
  }

  tags = {
    Name = "app-rt-${var.env}-${each.value}"
  }

}

# DB Route Table
resource "aws_route_table" "db_rt_prod" {
  vpc_id = aws_vpc.prod_vpc.id

  tags = {
    Name = "db-rt-${var.env}"
  }

}

# Route Tableの関連付け(パブリック)
resource "aws_route_table_association" "public_rta" {
  for_each       = var.az_suffixes
  subnet_id      = aws_subnet.prod_subnet["${var.env}-public-${each.value}"].id
  route_table_id = aws_route_table.public_rt_prod.id

}

# Route Tableの関連付け（App）
resource "aws_route_table_association" "app_rta" {
  for_each       = var.az_suffixes
  subnet_id      = aws_subnet.prod_subnet["${var.env}-app-${each.value}"].id
  route_table_id = aws_route_table.app_rt_prod[each.value].id

}

# Route Tableの関連付け（DB）
resource "aws_route_table_association" "db_rta" {
  for_each       = var.az_suffixes
  subnet_id      = aws_subnet.prod_subnet["${var.env}-db-${each.value}"].id
  route_table_id = aws_route_table.db_rt_prod.id

}

# VPC Endpoint S3 Gateway Type
resource "aws_vpc_endpoint" "vpc_ep_s3_gw_prod" {
  vpc_id            = aws_vpc.prod_vpc.id
  service_name      = "com.amazonaws.${var.aws_region}.s3"
  vpc_endpoint_type = "Gateway"
  route_table_ids   = [for rt in aws_route_table.app_rt_prod : rt.id]

  tags = {
    Name = "vpc-ep-s3-gwt-${var.env}"
  }
}