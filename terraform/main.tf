terraform {
  required_version = ">= 1.5.0"
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
    archive = {
      source  = "hashicorp/archive"
      version = "~> 2.0"
    }
  }
}

provider "aws" {
  region = var.region

  default_tags {
    tags = {
      Project = var.project_tag
    }
  }
}

module "vpc" {
  source      = "./modules/vpc"
  vpc_name    = var.vpc_name
  project_tag = var.project_tag
  region      = var.region
}

module "eks" {
  source             = "./modules/eks"
  cluster_name       = var.cluster_name
  project_tag        = var.project_tag
  vpc_id             = module.vpc.vpc_id
  private_subnet_ids = module.vpc.private_subnet_ids
  public_subnet_ids  = module.vpc.public_subnet_ids
}

module "rds" {
  source                 = "./modules/rds"
  project_tag            = var.project_tag
  vpc_id                 = module.vpc.vpc_id
  private_subnet_ids     = module.vpc.private_subnet_ids
  node_security_group_id = module.eks.node_security_group_id
  db_password_mysql      = var.db_password_mysql
  db_password_postgres   = var.db_password_postgres
}

module "dynamodb" {
  source      = "./modules/dynamodb"
  project_tag = var.project_tag
}

module "serverless" {
  source      = "./modules/serverless"
  project_tag = var.project_tag
  student_id  = var.student_id
}

module "iam" {
  source            = "./modules/iam"
  project_tag       = var.project_tag
  assets_bucket_arn = module.serverless.assets_bucket_arn
}
