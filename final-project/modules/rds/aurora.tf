resource "aws_rds_cluster" "main" {
  count = var.use_aurora ? 1 : 0

  cluster_identifier = var.identifier
  engine             = var.engine
  engine_version     = data.aws_rds_engine_version.selected.version
  engine_mode        = "provisioned"

  database_name   = var.database_name
  master_username = var.master_username
  port            = local.database_port

  manage_master_user_password = true
  storage_encrypted           = true

  db_subnet_group_name            = aws_db_subnet_group.main.name
  vpc_security_group_ids          = [aws_security_group.database.id]
  db_cluster_parameter_group_name = aws_rds_cluster_parameter_group.aurora[0].name

  backup_retention_period = var.backup_retention_period
  deletion_protection     = var.deletion_protection
  skip_final_snapshot     = var.skip_final_snapshot

  final_snapshot_identifier = var.skip_final_snapshot ? null : "${var.identifier}-final"

  copy_tags_to_snapshot = true
  apply_immediately     = false

  lifecycle {
    precondition {
      condition     = !var.multi_az || length(local.database_availability_zones) >= 2
      error_message = "Aurora Multi-AZ requires subnets in at least two distinct availability zones."
    }

    precondition {
      condition     = contains(["aurora-postgresql", "aurora-mysql"], var.engine)
      error_message = "Aurora requires aurora-postgresql or aurora-mysql as the engine."
    }
  }

  tags = local.common_tags
}

resource "aws_rds_cluster_instance" "writer" {
  count = var.use_aurora ? 1 : 0

  availability_zone  = var.multi_az ? try(local.database_availability_zones[0], null) : null
  identifier         = "${var.identifier}-writer"
  cluster_identifier = aws_rds_cluster.main[0].id
  instance_class     = var.instance_class
  engine             = aws_rds_cluster.main[0].engine
  engine_version     = aws_rds_cluster.main[0].engine_version

  db_subnet_group_name    = aws_db_subnet_group.main.name
  db_parameter_group_name = aws_db_parameter_group.main.name

  publicly_accessible        = false
  auto_minor_version_upgrade = true
  promotion_tier             = 0

  tags = local.common_tags
}

resource "aws_rds_cluster_instance" "reader" {
  count = var.use_aurora && var.multi_az ? 1 : 0

  availability_zone  = try(local.database_availability_zones[1], null)
  identifier         = "${var.identifier}-reader"
  cluster_identifier = aws_rds_cluster.main[0].id
  instance_class     = var.instance_class
  engine             = aws_rds_cluster.main[0].engine
  engine_version     = aws_rds_cluster.main[0].engine_version

  db_subnet_group_name    = aws_db_subnet_group.main.name
  db_parameter_group_name = aws_db_parameter_group.main.name

  publicly_accessible        = false
  auto_minor_version_upgrade = true
  promotion_tier             = 1

  depends_on = [aws_rds_cluster_instance.writer]

  tags = local.common_tags
}
