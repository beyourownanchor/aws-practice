variable "aws_region" {
  description = "AWSリージョン"
  type        = string
}

variable "project" {
  description = "Projectタグ"
  type        = string
}

variable "env" {
  description = "環境名"
  type        = string
}

variable "prefix" {
  description = "リソースのPrefix"
  type        = string
}

variable "vpc_cidr" {
  description = "VPCのCIDRブロック"
  type        = string
}

variable "subnet_map_list" {
  description = "サブネットの設定一覧"
  type = list(object({
    name = string
    cidr = string
    az   = string
  }))

}

variable "az_suffixes" {
  description = "AZの識別名"
  type        = set(string)

}


variable "sg_names" {
  description = "SGの名前一覧"
  type        = set(string)

}

variable "sg_ingress_rule_for_alb" {
  type = map(object({
    from_port   = number
    to_port     = number
    ip_protocol = string
    cidr_ipv4   = string
  }))

}

variable "sg_to_sg_rules" {
  type = map(object({
    from_port           = number
    to_port             = number
    ip_protocol         = string
    source_sg_name      = string
    destination_sg_name = string
  }))

}

variable "sg_egress_rule_for_cidr" {
  type = map(object({
    from_port      = number
    to_port        = number
    ip_protocol    = string
    cidr_ipv4      = string
    source_sg_name = string

  }))

}
