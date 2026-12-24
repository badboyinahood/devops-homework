variable "namespace" {
  description = "Kubernetes namespace for Argo CD"
  type        = string
  default     = "argocd"
}

variable "release_name" {
  description = "Helm release name for Argo CD"
  type        = string
  default     = "argocd"
}

variable "chart_version" {
  description = "Version of the Argo CD Helm chart"
  type        = string
  default     = "10.20.12"
}

variable "gitops_repo_url" {
  description = "URL of the GitOps repository"
  type        = string
}

variable "gitops_target_revision" {
  description = "GitOps repository branch"
  type        = string
  default     = "main"
}

variable "gitops_chart_path" {
  description = "Path to the Django Helm chart in the GitOps repository"
  type        = string
  default     = "charts/django-app"
}

variable "application_name" {
  description = "Argo CD application name"
  type        = string
  default     = "django-app"
}

variable "application_namespace" {
  description = "Kubernetes namespace for the Django application"
  type        = string
  default     = "django"
}
