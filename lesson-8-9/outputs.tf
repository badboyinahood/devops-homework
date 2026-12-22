# S3 Backend outputs

output "s3_bucket_name" {
  description = "Name of the Terraform state bucket"
  value       = module.s3_backend.bucket_name
}

output "s3_bucket_url" {
  description = "URL of the Terraform state bucket"
  value       = module.s3_backend.bucket_url
}

output "dynamodb_table_name" {
  description = "Name of the DynamoDB locking table"
  value       = module.s3_backend.dynamodb_table_name
}

# VPC outputs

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

output "internet_gateway_id" {
  description = "ID of the Internet Gateway"
  value       = module.vpc.internet_gateway_id
}

output "nat_gateway_id" {
  description = "ID of the NAT Gateway"
  value       = module.vpc.nat_gateway_id
}

output "nat_public_ip" {
  description = "Public IP of the NAT Gateway"
  value       = module.vpc.nat_public_ip
}

# ECR outputs

output "ecr_repository_name" {
  description = "Name of the ECR repository"
  value       = module.ecr.repository_name
}

output "ecr_repository_url" {
  description = "URL of the ECR repository"
  value       = module.ecr.repository_url
}

output "ecr_repository_arn" {
  description = "ARN of the ECR repository"
  value       = module.ecr.repository_arn
}

output "eks_cluster_name" {
  description = "Name of the EKS cluster"
  value       = module.eks.cluster_name
}

output "eks_cluster_endpoint" {
  description = "Kubernetes API endpoint"
  value       = module.eks.cluster_endpoint
}

output "eks_cluster_version" {
  description = "Kubernetes version"
  value       = module.eks.cluster_version
}

output "eks_cluster_arn" {
  description = "ARN of the EKS cluster"
  value       = module.eks.cluster_arn
}

output "eks_node_group_name" {
  description = "Name of the EKS managed node group"
  value       = module.eks.node_group_name
}

output "eks_kubeconfig_command" {
  description = "Command to configure kubectl access"
  value       = "aws eks update-kubeconfig --region eu-north-1 --name ${module.eks.cluster_name}"
}

output "jenkins_namespace" {
  description = "Jenkins Kubernetes namespace"
  value       = module.jenkins.namespace
}

output "jenkins_release_name" {
  description = "Jenkins Helm release name"
  value       = module.jenkins.release_name
}

output "jenkins_port_forward_command" {
  description = "Command to access Jenkins"
  value       = module.jenkins.port_forward_command
}

output "argocd_namespace" {
  description = "Argo CD Kubernetes namespace"
  value       = module.argo_cd.namespace
}

output "argocd_release_name" {
  description = "Argo CD Helm release name"
  value       = module.argo_cd.release_name
}

output "argocd_application_name" {
  description = "Argo CD application name"
  value       = module.argo_cd.application_name
}

output "gitops_repo_url" {
  description = "GitOps repository URL"
  value       = module.argo_cd.gitops_repo_url
}

output "argocd_port_forward_command" {
  description = "Command to access Argo CD"
  value       = module.argo_cd.port_forward_command
}
