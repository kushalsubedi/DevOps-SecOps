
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
