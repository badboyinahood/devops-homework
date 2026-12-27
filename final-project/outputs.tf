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

output "ecr_repository_url" {
  description = "URL of the ECR repository"
  value       = module.ecr.repository_url
}

output "eks_cluster_name" {
  description = "Name of the EKS cluster"
  value       = module.eks.cluster_name
}

output "eks_cluster_endpoint" {
  description = "EKS Kubernetes API endpoint"
  value       = module.eks.cluster_endpoint
}

output "eks_cluster_version" {
  description = "Kubernetes version"
  value       = module.eks.cluster_version
}

output "eks_node_group_name" {
  description = "Name of the EKS managed node group"
  value       = module.eks.node_group_name
}

output "kubeconfig_command" {
  description = "Command to configure kubectl access"
  value       = "aws eks update-kubeconfig --region ${var.aws_region} --name ${module.eks.cluster_name}"
}

output "jenkins_namespace" {
  description = "Jenkins Kubernetes namespace"
  value       = module.jenkins.namespace
}

output "jenkins_port_forward_command" {
  description = "Command to access Jenkins locally"
  value       = module.jenkins.port_forward_command
}

output "argocd_namespace" {
  description = "Argo CD Kubernetes namespace"
  value       = module.argo_cd.namespace
}

output "argocd_port_forward_command" {
  description = "Command to access Argo CD locally"
  value       = module.argo_cd.port_forward_command
}

output "gitops_repository_url" {
  description = "GitOps repository URL"
  value       = module.argo_cd.gitops_repo_url
}

output "monitoring_namespace" {
  description = "Monitoring Kubernetes namespace"
  value       = module.monitoring.namespace
}

output "grafana_port_forward_command" {
  description = "Command to access Grafana locally"
  value       = module.monitoring.grafana_port_forward_command
}
