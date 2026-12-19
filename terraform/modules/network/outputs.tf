output "vpc_id" {
  description = "VPCのID"
  value       = aws_vpc.prod_vpc.id

}

output "subnet_ids" {
  description = "SubnetのID"
  value       = { for name, subnet in aws_subnet.prod_subnet : name => subnet.id }

}