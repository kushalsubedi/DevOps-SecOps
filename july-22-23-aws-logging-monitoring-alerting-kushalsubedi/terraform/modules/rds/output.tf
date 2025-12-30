output "rds_instance_endpoint" {
  description = "RDS PostgreSQL endpoint"
  value       = aws_db_instance.postgres17.endpoint
}

output "rds_instance_id" {
  description = "RDS instance identifier"
  value       = aws_db_instance.postgres17.id
}

output "rds_instance_arn" {
  description = "RDS instance ARN"
  value       = aws_db_instance.postgres17.arn
}

# output "ecs_security_group_id" {
#   description = "ECS security group ID created inside the module"
#   value       = aws_security_group.ecs_sg.id
# }

output "rds_security_group_id" {
  description = "RDS security group ID created inside the module"
  value       = aws_security_group.rds_sg.id
}
