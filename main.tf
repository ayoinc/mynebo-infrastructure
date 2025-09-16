terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

provider "aws" {
  region = var.aws_region
}

data "aws_availability_zones" "available" {
  state = "available"
}

resource "random_string" "suffix" {
  length  = 8
  special = false
  upper   = false
}

# SSL Certificates (optional)
module "certificates" {
  source      = "./modules/certificates"
  project_name = var.project_name
  domain_name  = var.domain_name
}

# Networking - VPC, Subnets, Security Groups
module "networking" {
  source             = "./modules/networking"
  project_name       = var.project_name
  availability_zones = slice(data.aws_availability_zones.available.names, 0, 2)
}

# Storage - S3 buckets
module "storage" {
  source        = "./modules/storage"
  project_name  = var.project_name
  random_suffix = random_string.suffix.result
}

# Database - RDS PostgreSQL with encryption
module "database" {
  source                     = "./modules/database"
  project_name               = var.project_name
  vpc_id                     = module.networking.vpc_id
  private_subnet_ids         = module.networking.private_subnet_ids
  database_security_group_id = module.networking.database_security_group_id
  db_name                    = "mynebo_db"
  db_username                = "mynebo_admin"
  db_password                = var.db_password
}

# Backend - Elastic Beanstalk with full configuration
module "backend" {
  source                = "./modules/backend"
  project_name          = var.project_name
  environment           = var.environment
  vpc_id                = module.networking.vpc_id
  public_subnet_ids     = module.networking.public_subnet_ids
  web_security_group_id = module.networking.web_security_group_id
  deployment_bucket     = module.storage.deployments_bucket_id
  source_code_path      = "../mynebo-backend-ssl.zip"
  ssl_certificate_arn   = module.certificates.certificate_arn
  
  environment_variables = {
    DB_HOST     = module.database.endpoint
    DB_PORT     = "5432"
    DB_NAME     = module.database.db_name
    DB_USER     = module.database.username
    DB_PASSWORD = var.db_password
    NODE_ENV    = "production"
    JWT_SECRET  = var.jwt_secret
    CORS_ORIGIN = var.domain_name != "" ? "https://${var.domain_name}" : "*"
  }
}

# Frontend - S3 + CloudFront with SSL
module "frontend" {
  source              = "./modules/frontend"
  project_name        = var.project_name
  random_suffix       = random_string.suffix.result
  domain_name         = var.domain_name
  ssl_certificate_arn = module.certificates.certificate_arn
}

# Monitoring - CloudWatch, Alarms, Dashboard
module "monitoring" {
  source                    = "./modules/monitoring"
  project_name              = var.project_name
  environment               = var.environment
  aws_region                = var.aws_region
  backend_environment_name  = "${var.project_name}-backend-${var.environment}"
  database_identifier       = "${var.project_name}-postgres"
}