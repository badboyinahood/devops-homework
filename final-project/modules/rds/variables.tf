variable "identifier" {
  description = "Unique identifier for the database deployment"
  type        = string
  default     = "app-db"
}

variable "use_aurora" {
  description = "Create an Aurora cluster instead of a standard RDS instance"
  type        = bool
  default     = false
}

variable "engine" {
  description = "Database engine: postgres, mysql, aurora-postgresql or aurora-mysql"
  type        = string
  default     = "postgres"

  validation {
    condition = contains([
      "postgres",
      "mysql",
      "aurora-postgresql",
      "aurora-mysql"
    ], var.engine)

    error_message = "Unsupported database engine."
  }
}

variable "engine_version" {
  description = "Database engine version"
  type        = string
  default     = null
}

variable "instance_class" {
  description = "Database instance class"
  type        = string
  default     = "db.t4g.micro"
}

variable "multi_az" {
  description = "Enable Multi-AZ standby for RDS or an additional reader for Aurora"
  type        = bool
  default     = false
}

variable "vpc_id" {
  description = "ID of the VPC hosting the database"
  type        = string
}

variable "subnet_ids" {
  description = "Private subnet IDs in at least two Availability Zones"
  type        = list(string)

  validation {
    condition     = length(distinct(var.subnet_ids)) >= 2
    error_message = "At least two distinct subnet IDs are required."
  }
}

variable "allowed_cidr_blocks" {
  description = "CIDR blocks allowed to connect to the database"
  type        = list(string)
  default     = []
}

variable "allowed_security_group_ids" {
  description = "Security groups allowed to connect to the database"
  type        = list(string)
  default     = []
}

variable "database_name" {
  description = "Name of the initial database"
  type        = string
  default     = "appdb"
}

variable "master_username" {
  description = "Master database username"
  type        = string
  default     = "dbadmin"
}

variable "allocated_storage" {
  description = "Allocated storage in GiB for standard RDS"
  type        = number
  default     = 20
}

variable "backup_retention_period" {
  description = "Number of days to retain automated backups"
  type        = number
  default     = 7
}

variable "deletion_protection" {
  description = "Protect the database from accidental deletion"
  type        = bool
  default     = true
}

variable "skip_final_snapshot" {
  description = "Skip the final snapshot when deleting the database"
  type        = bool
  default     = false
}

variable "max_connections" {
  description = "Maximum number of database connections"
  type        = number
  default     = 100
}

variable "log_statement" {
  description = "PostgreSQL statement logging level"
  type        = string
  default     = "ddl"

  validation {
    condition = contains([
      "none", "ddl", "mod", "all"
    ], var.log_statement)

    error_message = "Invalid PostgreSQL statement logging level."
  }
}

variable "work_mem" {
  description = "PostgreSQL working memory in kilobytes"
  type        = number
  default     = 4096
}

variable "tags" {
  description = "Additional tags for database resources"
  type        = map(string)
  default     = {}
}
