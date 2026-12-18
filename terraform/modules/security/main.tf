terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
  }
}

resource "aws_security_group" "sg_prod" {
  for_each = var.sg_names
  name     = each.value
  vpc_id   = var.vpc_id

}

resource "aws_vpc_security_group_ingress_rule" "sg_rule_for_alb_in" {
  for_each = var.sg_ingress_rule_for_alb

  security_group_id = aws_security_group.sg_prod["sg-alb"].id
  from_port         = each.value.from_port
  to_port           = each.value.to_port
  ip_protocol       = each.value.ip_protocol
  cidr_ipv4         = each.value.cidr_ipv4

}

resource "aws_vpc_security_group_ingress_rule" "sg_to_sg_rule_in" {
  for_each = var.sg_to_sg_rules

  security_group_id            = aws_security_group.sg_prod[each.value.destination_sg_name].id
  from_port                    = each.value.from_port
  to_port                      = each.value.to_port
  ip_protocol                  = each.value.ip_protocol
  referenced_security_group_id = aws_security_group.sg_prod[each.value.source_sg_name].id

}

resource "aws_vpc_security_group_egress_rule" "sg_to_sg_rule_out" {
  for_each = var.sg_to_sg_rules

  security_group_id            = aws_security_group.sg_prod[each.value.source_sg_name].id
  from_port                    = each.value.from_port
  to_port                      = each.value.to_port
  ip_protocol                  = each.value.ip_protocol
  referenced_security_group_id = aws_security_group.sg_prod[each.value.destination_sg_name].id
}

resource "aws_vpc_security_group_egress_rule" "sg_rule_to_cidr" {
  for_each = var.sg_egress_rule_for_cidr

  security_group_id = aws_security_group.sg_prod[each.value.source_sg_name].id
  from_port         = each.value.from_port
  to_port           = each.value.to_port
  ip_protocol       = each.value.ip_protocol
  cidr_ipv4         = each.value.cidr_ipv4

}