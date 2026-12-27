resource "aws_db_instance" "main" {
  count = var.use_aurora ? 0 : 1

  identifier     = var.identifier
  engine         = var.engine
  engine_version = data.aws_rds_engine_version.selected.version
  instance_class = var.instance_class

  db_name  = var.database_name
  username = var.master_username
  port     = local.database_port

  manage_master_user_password = true

  allocated_storage = var.allocated_storage
  storage_type      = "gp3"
  storage_encrypted = true

  db_subnet_group_name   = aws_db_subnet_group.main.name
  vpc_security_group_ids = [aws_security_group.database.id]
  parameter_group_name   = aws_db_parameter_group.main.name

  publicly_accessible = false
  multi_az            = var.multi_az

  backup_retention_period = var.backup_retention_period
  deletion_protection     = var.deletion_protection
  skip_final_snapshot     = var.skip_final_snapshot

  final_snapshot_identifier = var.skip_final_snapshot ? null : "${var.identifier}-final"

  auto_minor_version_upgrade = true
  copy_tags_to_snapshot      = true
  apply_immediately          = false

  lifecycle {
    precondition {
      condition     = contains(["postgres", "mysql"], var.engine)
      error_message = "Standard RDS requires postgres or mysql as the engine."
    }
  }

  tags = local.common_tags
}
