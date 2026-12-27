output "namespace" {
  description = "Jenkins Kubernetes namespace"
  value       = kubernetes_namespace_v1.jenkins.metadata[0].name
}

output "release_name" {
  description = "Jenkins Helm release name"
  value       = helm_release.jenkins.name
}

output "agent_service_account" {
  description = "Service account used by Jenkins agents"
  value       = kubernetes_service_account_v1.agent.metadata[0].name
}

output "storage_class_name" {
  description = "StorageClass used by Jenkins"
  value       = kubernetes_storage_class_v1.jenkins.metadata[0].name
}

output "port_forward_command" {
  description = "Command to access Jenkins locally"
  value       = "kubectl -n ${var.namespace} port-forward svc/${var.release_name} 8080:8080"
}
