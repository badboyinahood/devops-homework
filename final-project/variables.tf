variable "aws_region" {
  description = "AWS deployment region"
  type        = string
  default     = "eu-north-1"
}

variable "project_name" {
  description = "Project name used for AWS resources"
  type        = string
  default     = "final-project"
}

variable "eks_public_access_cidrs" {
  description = "CIDR blocks allowed to access the EKS public API"
  type        = list(string)
  default     = ["16.171.132.158/32"]
}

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
  default     = "18.3"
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
  default     = false
}

variable "skip_final_snapshot" {
  description = "Skip the final database snapshot on deletion"
  type        = bool
  default     = true
}

variable "backup_retention_period" {
  description = "Database backup retention period in days"
  type        = number
  default     = 1
}
