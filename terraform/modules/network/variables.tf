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

variable "aws_region" {
  description = "AWSリージョン"
  type        = string
}