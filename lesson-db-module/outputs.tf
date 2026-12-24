output "vpc_id" {
  description = "ID of the VPC"
  value       = module.vpc.vpc_id
}

output "public_subnet_ids" {
  description = "IDs of the public subnets"
  value       = module.vpc.public_subnet_ids
}

output "private_subnet_ids" {
  description = "IDs of the private subnets"
  value       = module.vpc.private_subnet_ids
}

output "database_endpoint" {
  description = "Database connection endpoint"
  value       = module.rds.endpoint
}

output "database_reader_endpoint" {
  description = "Aurora reader endpoint"
  value       = module.rds.reader_endpoint
}

output "database_port" {
  description = "Database connection port"
  value       = module.rds.port
}

output "database_name" {
  description = "Initial database name"
  value       = module.rds.database_name
}

output "database_identifier" {
  description = "Database deployment identifier"
  value       = module.rds.identifier
}

output "database_engine" {
  description = "Database engine"
  value       = module.rds.engine
}

output "database_engine_version" {
  description = "Database engine version"
  value       = module.rds.engine_version
}

output "database_security_group_id" {
  description = "Database security group ID"
  value       = module.rds.security_group_id
}

output "database_subnet_group_name" {
  description = "Database subnet group name"
  value       = module.rds.subnet_group_name
}

output "database_parameter_group_name" {
  description = "Database parameter group name"
  value       = module.rds.parameter_group_name
}

output "database_cluster_parameter_group_name" {
  description = "Aurora cluster parameter group name"
  value       = module.rds.cluster_parameter_group_name
}

output "database_master_secret_arn" {
  description = "ARN of the AWS-managed database credentials secret"
  value       = module.rds.master_user_secret_arn
}

output "database_use_aurora" {
  description = "Whether Aurora mode is enabled"
  value       = module.rds.use_aurora
}
