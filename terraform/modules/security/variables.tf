variable "vpc_id" {
  description = "VPCのID"
  type        = string

}

variable "subnet_ids" {
  description = "SubnetのID一覧"
  type        = map(string)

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