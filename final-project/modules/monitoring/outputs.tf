output "namespace" {
  description = "Kubernetes namespace of the monitoring stack"
  value       = helm_release.monitoring.namespace
}

output "release_name" {
  description = "Name of the monitoring Helm release"
  value       = helm_release.monitoring.name
}

output "grafana_service_name" {
  description = "Expected name of the Grafana Kubernetes service"
  value       = "grafana"
}

output "grafana_port_forward_command" {
  description = "Command to access Grafana locally"
  value       = "kubectl port-forward svc/grafana 3000:80 -n ${helm_release.monitoring.namespace}"
}
