terraform {
  required_version = ">= 1.10.0, < 2.0.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }

    helm = {
      source  = "hashicorp/helm"
      version = "~> 3.0"
    }

    kubernetes = {
      source  = "hashicorp/kubernetes"
      version = "~> 2.0"
    }
  }
}

provider "aws" {
  region = var.aws_region

  default_tags {
    tags = {
      Project   = var.project_name
      ManagedBy = "Terraform"
    }
  }
}

module "s3_backend" {
  source      = "./modules/s3-backend"
  bucket_name = "badboyinahood-final-project-tfstate-eu-north-1"
  table_name  = "terraform-locks-final-project"
  environment = var.project_name
}

module "vpc" {
  source             = "./modules/vpc"
  environment        = var.project_name
  vpc_cidr_block     = "10.0.0.0/16"
  public_subnets     = ["10.0.1.0/24", "10.0.2.0/24", "10.0.3.0/24"]
  private_subnets    = ["10.0.4.0/24", "10.0.5.0/24", "10.0.6.0/24"]
  availability_zones = ["${var.aws_region}a", "${var.aws_region}b", "${var.aws_region}c"]
  vpc_name           = "${var.project_name}-vpc"
  enable_nat_gateway = true
}

module "ecr" {
  source       = "./modules/ecr"
  environment  = var.project_name
  ecr_name     = "${var.project_name}-ecr"
  scan_on_push = true
}

module "eks" {
  source = "./modules/eks"

  cluster_name        = "${var.project_name}-eks"
  cluster_version     = "1.35"
  subnet_ids          = module.vpc.private_subnet_ids
  public_access_cidrs = var.eks_public_access_cidrs
  ecr_repository_arn  = module.ecr.repository_arn

  instance_types = ["m7i-flex.large"]
  desired_size   = 2
  min_size       = 2
  max_size       = 2
  disk_size      = 20

  depends_on = [module.vpc]
}

module "rds" {
  source = "./modules/rds"

  identifier     = "${var.project_name}-db"
  use_aurora     = var.use_aurora
  engine         = var.engine
  engine_version = var.engine_version
  instance_class = var.instance_class
  multi_az       = var.multi_az

  vpc_id     = module.vpc.vpc_id
  subnet_ids = module.vpc.private_subnet_ids

  allowed_security_group_ids = [
    module.eks.cluster_security_group_id
  ]

  database_name   = "appdb"
  master_username = "dbadmin"

  allocated_storage       = 20
  backup_retention_period = var.backup_retention_period
  deletion_protection     = var.deletion_protection
  skip_final_snapshot     = var.skip_final_snapshot

  max_connections = 100
  log_statement   = "ddl"
  work_mem        = 4096

  tags = {
    Environment = "development"
    Component   = "database"
  }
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
  gitops_target_revision = "final-project"
  gitops_chart_path      = "charts/django-app"
  application_name       = "django-app"
  application_namespace  = "django"

  depends_on = [module.eks]
}

module "monitoring" {
  source = "./modules/monitoring"

  namespace     = "monitoring"
  release_name  = "monitoring"
  chart_version = "96.11.0"

  depends_on = [module.eks]
}
