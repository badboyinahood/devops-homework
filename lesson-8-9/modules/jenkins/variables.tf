variable "namespace" {
  description = "Kubernetes namespace for Jenkins"
  type        = string
  default     = "jenkins"
}

variable "release_name" {
  description = "Helm release name for Jenkins"
  type        = string
  default     = "jenkins"
}

variable "chart_version" {
  description = "Version of the Jenkins Helm chart"
  type        = string
  default     = "5.15.20"
}

variable "storage_size" {
  description = "Persistent storage size for Jenkins"
  type        = string
  default     = "10Gi"
}

variable "storage_class_name" {
  description = "StorageClass used by Jenkins"
  type        = string
  default     = "jenkins-gp3"
}
