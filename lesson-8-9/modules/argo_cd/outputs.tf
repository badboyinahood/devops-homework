output "namespace" {
  description = "Argo CD Kubernetes namespace"
  value       = kubernetes_namespace_v1.argocd.metadata[0].name
}

output "release_name" {
  description = "Argo CD Helm release name"
  value       = helm_release.argocd.name
}

output "application_name" {
  description = "Argo CD application name"
  value       = var.application_name
}

output "gitops_repo_url" {
  description = "GitOps repository URL"
  value       = var.gitops_repo_url
}

output "port_forward_command" {
  description = "Command to access the Argo CD web interface"
  value       = "kubectl -n ${var.namespace} port-forward svc/${var.release_name}-server 8081:443"
}
