output "sg_ids" {
  description = "SGの一覧"
  value       = { for name, sg in aws_security_group.sg_prod : name => sg.id }

}