locals {
  is_postgresql = contains(["postgres", "aurora-postgresql"], var.engine)
  database_port = local.is_postgresql ? 5432 : 3306

  common_tags = merge(var.tags, {
    Name = var.identifier
  })
}

resource "aws_db_subnet_group" "main" {
  name        = "${var.identifier}-subnets"
  description = "Private subnets for the database"
  subnet_ids  = var.subnet_ids

  tags = local.common_tags
}

resource "aws_security_group" "database" {
  name        = "${var.identifier}-sg"
  description = "Security group for database access"
  vpc_id      = var.vpc_id

  tags = local.common_tags
}

resource "aws_vpc_security_group_ingress_rule" "cidr" {
  for_each = toset(var.allowed_cidr_blocks)

  security_group_id = aws_security_group.database.id
  description       = "Database access from allowed CIDR"
  cidr_ipv4         = each.value
  from_port         = local.database_port
  to_port           = local.database_port
  ip_protocol       = "tcp"
}

resource "aws_vpc_security_group_ingress_rule" "security_group" {
  count = length(var.allowed_security_group_ids)

  security_group_id            = aws_security_group.database.id
  description                  = "Database access from allowed security group"
  referenced_security_group_id = var.allowed_security_group_ids[count.index]
  from_port                    = local.database_port
  to_port                      = local.database_port
  ip_protocol                  = "tcp"
}

data "aws_rds_engine_version" "selected" {
  engine  = var.engine
  version = var.engine_version
}

locals {
  database_parameters = merge(
    {
      max_connections = {
        value        = tostring(var.max_connections)
        apply_method = local.is_postgresql ? "pending-reboot" : "immediate"
      }
    },
    local.is_postgresql ? {
      log_statement = {
        value        = var.log_statement
        apply_method = "immediate"
      }
      work_mem = {
        value        = tostring(var.work_mem)
        apply_method = "immediate"
      }
    } : {}
  )
}

resource "aws_db_parameter_group" "main" {
  name_prefix = "${var.identifier}-"
  family      = data.aws_rds_engine_version.selected.parameter_group_family
  description = "Custom database instance parameters"

  dynamic "parameter" {
    for_each = local.database_parameters

    content {
      name         = parameter.key
      value        = parameter.value.value
      apply_method = parameter.value.apply_method
    }
  }

  lifecycle {
    create_before_destroy = true
  }

  tags = local.common_tags
}

resource "aws_rds_cluster_parameter_group" "aurora" {
  count = var.use_aurora ? 1 : 0

  name_prefix = "${var.identifier}-cluster-"
  family      = data.aws_rds_engine_version.selected.parameter_group_family
  description = "Custom Aurora cluster parameter group"

  lifecycle {
    create_before_destroy = true
  }

  tags = local.common_tags
}
