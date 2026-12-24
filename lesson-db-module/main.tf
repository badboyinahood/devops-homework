terraform {
  required_version = ">= 1.10.0, < 2.0.0"

  required_providers {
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
      Project   = "lesson-db-module"
      ManagedBy = "Terraform"
    }
  }
}

module "s3_backend" {
  source      = "./modules/s3-backend"
  bucket_name = "badboyinahood-lesson-db-module-tfstate-eu-north-1"
  table_name  = "terraform-locks-lesson-db-module"
  environment = "lesson-db-module"
}

module "vpc" {
  environment        = "lesson-db-module"
  source             = "./modules/vpc"
  vpc_cidr_block     = "10.0.0.0/16"
  public_subnets     = ["10.0.1.0/24", "10.0.2.0/24", "10.0.3.0/24"]
  private_subnets    = ["10.0.4.0/24", "10.0.5.0/24", "10.0.6.0/24"]
  availability_zones = ["eu-north-1a", "eu-north-1b", "eu-north-1c"]
  vpc_name           = "lesson-db-module-vpc"
  enable_nat_gateway = false
}

module "rds" {
  source = "./modules/rds"

  identifier     = "lesson-db-module-db"
  use_aurora     = var.use_aurora
  engine         = var.engine
  engine_version = var.engine_version
  instance_class = var.instance_class
  multi_az       = var.multi_az

  vpc_id     = module.vpc.vpc_id
  subnet_ids = module.vpc.private_subnet_ids

  allowed_cidr_blocks = ["10.0.0.0/16"]

  database_name   = "appdb"
  master_username = "dbadmin"

  allocated_storage       = 20
  backup_retention_period = var.backup_retention_period

  deletion_protection = var.deletion_protection
  skip_final_snapshot = var.skip_final_snapshot

  max_connections = 100
  log_statement   = "ddl"
  work_mem        = 4096

  tags = {
    Environment = "development"
    Component   = "database"
  }
}
