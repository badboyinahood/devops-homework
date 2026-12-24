variable "use_aurora" {
  description = "Enable Aurora instead of standard RDS"
  type        = bool
  default     = false
}

variable "engine" {
  description = "Database engine"
  type        = string
  default     = "postgres"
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
  description = "Enable additional database availability"
  type        = bool
  default     = false
}

variable "deletion_protection" {
  description = "Protect the database from accidental deletion"
  type        = bool
  default     = true
}

variable "skip_final_snapshot" {
  description = "Skip the final database snapshot on deletion"
  type        = bool
  default     = false
}

variable "backup_retention_period" {
  description = "Database backup retention period in days"
  type        = number
  default     = 7
}
