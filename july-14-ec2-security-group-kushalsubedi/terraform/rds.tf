resource "aws_kms_key" "rds_cmk" {
  description             = "KMS CMK for RDS encryption (${var.kushal_user})"
  enable_key_rotation     = true
  deletion_window_in_days = 7

  tags = {
    Name    = "${var.kushal_user}-rds-kms"
    Creator = var.kushal_user
  }
}

resource "aws_secretsmanager_secret" "rds_secret" {
  name        = "rds-db-secret-kushal"
  description = "PostgreSQL credentials for RDS"
  kms_key_id  = aws_kms_key.rds_cmk.id
}

resource "aws_secretsmanager_secret_version" "rds_secret_version" {
  secret_id     = aws_secretsmanager_secret.rds_secret.id
  secret_string = jsonencode({
    username = var.db_user_name
    password = var.db_password
  })
}

resource "aws_db_subnet_group" "rds_private_subnet_group" {
  name       = "${var.kushal_user}-private-subnet-group"
  subnet_ids = var.private_subnet_ids

  tags = {
    Name    = "RDS Private Subnet Group - ${var.kushal_user}"
    Creator = var.kushal_user
  }
}

resource "aws_db_parameter_group" "custom_pg_param_group" {
  name        = "custom-pg17-kushal-param-group"
  family      = "postgres17"
  description = "Custom parameter group for PostgreSQL 17"

  tags = {
    Name    = "Custom PG Parameter Group - ${var.kushal_user}"
    Creator = var.kushal_user
  }
}

resource "aws_security_group" "rds_sg" {
  name        = "${var.kushal_user}-rds-sg"
  description = "Allow PostgreSQL access from EC2"
  vpc_id      = data.aws_vpc.kushalvpc.id

  tags = {
    Name    = "${var.kushal_user}-rds-sg"
    Creator = var.kushal_user
  }
}

resource "aws_vpc_security_group_ingress_rule" "rds_postgres_ingress" {
  security_group_id            = aws_security_group.rds_sg.id
  description                  = "Allow EC2 to access RDS PostgreSQL"
  from_port                    = 5432
  to_port                      = 5432
  ip_protocol                  = "tcp"
  referenced_security_group_id = aws_security_group.sg.id
}

locals {
  rds_secret_values = jsondecode(aws_secretsmanager_secret_version.rds_secret_version.secret_string)
}


resource "aws_db_instance" "postgres17" {
  identifier                 = "postgres-${var.kushal_user}"
  engine                     = "postgres"
  engine_version             = "17.5"
  instance_class             = "db.t3.micro"
  allocated_storage          = 20
  storage_type               = "gp3"
  db_name                    = "postgres"
  port                       = var.db_port
  username                   = local.rds_secret_values.username
  password                   = local.rds_secret_values.password
  vpc_security_group_ids     = [aws_security_group.rds_sg.id]
  db_subnet_group_name       = aws_db_subnet_group.rds_private_subnet_group.name
  parameter_group_name       = aws_db_parameter_group.custom_pg_param_group.name
  storage_encrypted          = true
  kms_key_id                 = aws_kms_key.rds_cmk.arn
  publicly_accessible        = false
  multi_az                   = false
  auto_minor_version_upgrade = false
  backup_retention_period    = 0
  deletion_protection        = false
  skip_final_snapshot        = true
  iam_database_authentication_enabled = false
  snapshot_identifier = "postgres-kushalsubedi-backup"



  tags = {
    Name    = "Postgres17-Instance-${var.kushal_user}"
    Creator = var.kushal_user
  }
}


data "aws_iam_policy_document" "rds_connect" {
  statement {
    effect = "Allow"
    actions = [
      "rds-db:connect"
    ]
    resources = [
      "arn:aws:rds-db:us-east-1:${data.aws_caller_identity.current.account_id}:dbuser:db-O3GGFM3MREB3R5YGZPOHDYMAM4/kushal"
    ]
  }
}

data "aws_region" "current" {}


resource "aws_iam_role" "ec2_rds_connect_role" {
  name = "${var.kushal_user}-ec2-rds-connect-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17",
    Statement = [
      {
        Effect = "Allow",
        Principal = {
          Service = "ec2.amazonaws.com"
        },
        Action = "sts:AssumeRole"
      }
    ]
  })
}

resource "aws_iam_policy" "rds_connect_policy" {
  name   = "${var.kushal_user}-rds-iam-connect"
  policy = data.aws_iam_policy_document.rds_connect.json
}

resource "aws_iam_role_policy_attachment" "attach_rds_connect" {
  role       = aws_iam_role.ec2_rds_connect_role.name
  policy_arn = aws_iam_policy.rds_connect_policy.arn
}

resource "aws_iam_instance_profile" "ec2_rds_connect_profile" {
  name = "${var.kushal_user}-rds-connect-profile"
  role = aws_iam_role.ec2_rds_connect_role.name
}
