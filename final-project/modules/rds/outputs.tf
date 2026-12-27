output "endpoint" {
  description = "Database endpoint for read and write connections"
  value = var.use_aurora ? (
    aws_rds_cluster.main[0].endpoint
  ) : aws_db_instance.main[0].address
}

output "reader_endpoint" {
  description = "Aurora reader endpoint, null for standard RDS"
  value       = var.use_aurora ? aws_rds_cluster.main[0].reader_endpoint : null
}

output "port" {
  description = "Database connection port"
  value       = local.database_port
}

output "database_name" {
  description = "Name of the initial database"
  value       = var.database_name
}

output "identifier" {
  description = "Database instance or cluster identifier"
  value       = var.identifier
}

output "engine" {
  description = "Database engine"
  value       = var.engine
}

output "engine_version" {
  description = "Selected database engine version"
  value       = data.aws_rds_engine_version.selected.version
}

output "security_group_id" {
  description = "ID of the database security group"
  value       = aws_security_group.database.id
}

output "subnet_group_name" {
  description = "Name of the database subnet group"
  value       = aws_db_subnet_group.main.name
}

output "parameter_group_name" {
  description = "Name of the database instance parameter group"
  value       = aws_db_parameter_group.main.name
}

output "cluster_parameter_group_name" {
  description = "Aurora cluster parameter group, null for standard RDS"
  value       = var.use_aurora ? aws_rds_cluster_parameter_group.aurora[0].name : null
}

output "master_user_secret_arn" {
  description = "ARN of the AWS-managed master credentials secret"
  value = var.use_aurora ? (
    aws_rds_cluster.main[0].master_user_secret[0].secret_arn
  ) : aws_db_instance.main[0].master_user_secret[0].secret_arn
}

output "use_aurora" {
  description = "Whether Aurora deployment mode is enabled"
  value       = var.use_aurora
}
