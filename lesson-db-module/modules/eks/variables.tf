variable "cluster_name" {
  description = "Name of the EKS cluster"
  type        = string
}

variable "cluster_version" {
  description = "Kubernetes version"
  type        = string
  default     = "1.35"
}

variable "subnet_ids" {
  description = "Private subnet IDs for EKS"
  type        = list(string)
}

variable "instance_types" {
  description = "EC2 instance types for worker nodes"
  type        = list(string)
  default     = ["m7i-flex.large"]
}

variable "desired_size" {
  description = "Desired number of worker nodes"
  type        = number
  default     = 2
}

variable "min_size" {
  description = "Minimum number of worker nodes"
  type        = number
  default     = 2
}

variable "max_size" {
  description = "Maximum number of worker nodes"
  type        = number
  default     = 2
}

variable "disk_size" {
  description = "Worker node disk size in GiB"
  type        = number
  default     = 20
}

variable "public_access_cidrs" {
  description = "CIDR blocks allowed to access the public EKS API"
  type        = list(string)
}

variable "ecr_repository_arn" {
  description = "ARN of the ECR repository used by Jenkins Agent"
  type        = string
}
