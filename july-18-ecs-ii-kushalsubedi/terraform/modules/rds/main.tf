# resource "aws_security_group" "ecs_sg" {
#   name        = "${var.kushal_user}-ecs-sg"
#   description = "Security group for ECS tasks or app"
#   vpc_id      = var.vpc_id

#   tags = {
#     Name    = "${var.kushal_user}-ecs-sg"
#     Creator = var.kushal_user
#   }
# }

resource "aws_security_group" "rds_sg" {
  name        = "${var.kushal_user}-rds-sg"
  description = "Allow PostgreSQL access from ECS"
  vpc_id      = var.vpc_id

  tags = {
    Name    = "${var.kushal_user}-rds-sg"
    Creator = var.kushal_user
  }
}

resource "aws_security_group_rule" "allow_ecs_to_rds" {
  type                     = "ingress"
  from_port                = 5432
  to_port                  = 5432
  protocol                 = "tcp"
  security_group_id        = aws_security_group.rds_sg.id
  source_security_group_id = var.sg_id
  # cidr_blocks              = ["0.0.0.0/0"]
  description = "Allow ECS SG to connect to RDS SG on PostgreSQL port"
}

resource "aws_db_subnet_group" "rds_private_subnet_group" {
  name       = "rds-private-subnets-${var.kushal_user}"
  subnet_ids = var.private_subnet_ids

  tags = {
    Name = "RDS subnet group for ${var.kushal_user}"
  }
}

resource "aws_secretsmanager_secret" "rds_secret" {
  name        = "rds-secret-${var.kushal_user}"
  description = "PostgreSQL credentials for RDS"
  kms_key_id  = var.rds_kms_key_arn
}

resource "aws_secretsmanager_secret_version" "rds_secret_version" {
  secret_id = aws_secretsmanager_secret.rds_secret.id
  secret_string = jsonencode({
    username = var.db_user_name
    password = var.db_password
  })
}

locals {
  rds_secret_values = jsondecode(aws_secretsmanager_secret_version.rds_secret_version.secret_string)
}

resource "aws_db_parameter_group" "custom_pg_param_group" {
  name        = "custom-pg17-${var.kushal_user}-param-group"
  family      = "postgres17"
  description = "Custom parameter group for PostgreSQL 17"

  tags = {
    Name    = "Custom PG Parameter Group - ${var.kushal_user}"
    Creator = var.kushal_user
  }
}

resource "aws_db_instance" "postgres17" {
  identifier                          = "postgres-${var.kushal_user}"
  engine                              = "postgres"
  engine_version                      = "17.5"
  instance_class                      = "db.t3.micro"
  allocated_storage                   = 20
  storage_type                        = "gp3"
  db_name                             = "postgres"
  port                                = var.db_port
  username                            = local.rds_secret_values.username
  password                            = local.rds_secret_values.password
  vpc_security_group_ids              = [aws_security_group.rds_sg.id]
  db_subnet_group_name                = aws_db_subnet_group.rds_private_subnet_group.name
  parameter_group_name                = aws_db_parameter_group.custom_pg_param_group.name
  storage_encrypted                   = true
  kms_key_id                          = var.rds_kms_key_arn
  publicly_accessible                 = false
  multi_az                            = false
  auto_minor_version_upgrade          = false
  backup_retention_period             = 0
  deletion_protection                 = false
  skip_final_snapshot                 = true
  iam_database_authentication_enabled = false

  tags = {
    Name    = "Postgres17-Instance-${var.kushal_user}"
    Creator = var.kushal_user
  }
}
