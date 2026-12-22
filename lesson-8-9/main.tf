terraform {
  required_version = ">= 1.10.0, < 2.0.0"

  required_providers {
    helm = {
      source  = "hashicorp/helm"
      version = "~> 3.0"
    }
    kubernetes = {
      source  = "hashicorp/kubernetes"
      version = "~> 2.0"
    }
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
  }
}

provider "aws" {
  region = "eu-north-1"

  default_tags {
    tags = {
      Project   = "lesson-8-9"
      ManagedBy = "Terraform"
    }
  }
}

module "s3_backend" {
  source      = "./modules/s3-backend"
  bucket_name = "badboyinahood-lesson-8-9-tfstate-eu-north-1"
  table_name  = "terraform-locks-lesson-8-9"
}

module "vpc" {
  source             = "./modules/vpc"
  vpc_cidr_block     = "10.0.0.0/16"
  public_subnets     = ["10.0.1.0/24", "10.0.2.0/24", "10.0.3.0/24"]
  private_subnets    = ["10.0.4.0/24", "10.0.5.0/24", "10.0.6.0/24"]
  availability_zones = ["eu-north-1a", "eu-north-1b", "eu-north-1c"]
  vpc_name           = "lesson-8-9-vpc"
}

module "ecr" {
  source       = "./modules/ecr"
  ecr_name     = "lesson-8-9-ecr"
  scan_on_push = true
}

module "eks" {
  source = "./modules/eks"

  cluster_name        = "lesson-8-9-eks"
  cluster_version     = "1.35"
  subnet_ids          = module.vpc.private_subnet_ids
  public_access_cidrs = ["13.60.27.225/32"]
  ecr_repository_arn  = module.ecr.repository_arn

  instance_types = ["m7i-flex.large"]
  desired_size   = 2
  min_size       = 2
  max_size       = 2
  disk_size      = 20

  depends_on = [module.vpc]
}

module "jenkins" {
  source = "./modules/jenkins"

  namespace          = "jenkins"
  release_name       = "jenkins"
  chart_version      = "5.15.20"
  storage_size       = "10Gi"
  storage_class_name = "jenkins-gp3"

  depends_on = [module.eks]
}

module "argo_cd" {
  source = "./modules/argo_cd"

  namespace              = "argocd"
  release_name           = "argocd"
  chart_version          = "10.20.12"
  gitops_repo_url        = "https://github.com/badboyinahood/devops-gitops.git"
  gitops_target_revision = "main"
  gitops_chart_path      = "charts/django-app"
  application_name       = "django-app"
  application_namespace  = "django"

  depends_on = [module.eks]
}
