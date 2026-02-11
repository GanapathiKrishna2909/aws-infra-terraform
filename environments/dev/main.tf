# =============================================================================
# Dev Environment - Root Configuration
# Wires all modules together for the development environment.
# Dev-specific settings: single NAT gateway, smaller instances, no multi-AZ,
# deletion protection off, snapshot skipped for fast teardown.
# =============================================================================

terraform {
  required_version = ">= 1.5.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
    random = {
      source  = "hashicorp/random"
      version = "~> 3.5"
    }
  }
}

provider "aws" {
  region = var.aws_region

  default_tags {
    tags = merge(
      {
        Project     = var.project_name
        Environment = var.environment
        ManagedBy   = "terraform"
        Repo        = "aws-infra-terraform"
      },
      var.extra_tags
    )
  }
}

# =============================================================================
# VPC
# =============================================================================
module "vpc" {
  source = "../../modules/vpc"

  project_name       = var.project_name
  environment        = var.environment
  vpc_cidr           = var.vpc_cidr
  availability_zones = var.availability_zones

  # One NAT gateway shared across all private subnets — saves ~$32/month in dev
  single_nat_gateway = true

  # Public subnets: ALB, NAT gateways
  public_subnet_cidrs = [
    cidrsubnet(var.vpc_cidr, 4, 0),
    cidrsubnet(var.vpc_cidr, 4, 1),
  ]

  # Private subnets: ECS tasks, Lambda
  private_subnet_cidrs = [
    cidrsubnet(var.vpc_cidr, 4, 4),
    cidrsubnet(var.vpc_cidr, 4, 5),
  ]

  # Data subnets: RDS, ElastiCache — no internet access
  data_subnet_cidrs = [
    cidrsubnet(var.vpc_cidr, 4, 8),
    cidrsubnet(var.vpc_cidr, 4, 9),
  ]

  enable_vpc_flow_logs = false   # reduce cost in dev
  enable_dns_hostnames = true
  enable_dns_support   = true
}

# =============================================================================
# IAM Roles
# =============================================================================
module "iam" {
  source = "../../modules/iam"

  project_name   = var.project_name
  environment    = var.environment
  aws_account_id = var.aws_account_id
  aws_region     = var.aws_region

  # Secret ARNs that the ECS task role needs read access to
  secret_arns = [
    "arn:aws:secretsmanager:${var.aws_region}:${var.aws_account_id}:secret:${var.project_name}/${var.environment}/*"
  ]

  # Allow GitHub Actions OIDC principal to assume the CI deploy role
  ci_trusted_principal_arns = var.github_actions_role_arn != "" ? [var.github_actions_role_arn] : []
}

# =============================================================================
# S3 Buckets
# =============================================================================
module "s3" {
  source = "../../modules/s3"

  project_name         = var.project_name
  environment          = var.environment
  aws_account_id       = var.aws_account_id
  assets_bucket_name   = var.s3_assets_bucket_name

  # Dev: shorter lifecycle rules, no cross-region replication
  logs_retention_days      = 30
  uploads_retention_days   = 90
  enable_cross_region_repl = false

  # Versioning enabled so developers can recover from accidental deletes
  enable_versioning = true
}

# =============================================================================
# Application Load Balancer
# =============================================================================
module "alb" {
  source = "../../modules/alb"

  project_name       = var.project_name
  environment        = var.environment
  vpc_id             = module.vpc.vpc_id
  public_subnet_ids  = module.vpc.public_subnet_ids
  app_port           = var.app_port

  # HTTPS optional in dev; if cert ARN provided, HTTPS listener is created
  acm_certificate_arn = var.acm_certificate_arn

  # Allow all inbound HTTP in dev for easier testing
  allowed_cidr_blocks = ["0.0.0.0/0"]

  # Access logs written to S3
  access_logs_bucket = module.s3.logs_bucket_id

  depends_on = [module.vpc, module.s3]
}

# =============================================================================
# RDS PostgreSQL
# =============================================================================
module "rds" {
  source = "../../modules/rds"

  project_name      = var.project_name
  environment       = var.environment
  vpc_id            = module.vpc.vpc_id
  subnet_ids        = module.vpc.data_subnet_ids
  app_sg_id         = module.ecs.app_security_group_id

  db_instance_class    = var.db_instance_class
  db_name              = var.db_name
  db_username          = var.db_username
  engine_version       = "15.4"
  allocated_storage    = 20
  max_allocated_storage = 100

  # Dev-friendly: no multi-AZ, no final snapshot, deletion protection off
  multi_az                    = false
  skip_final_snapshot         = true
  deletion_protection         = false
  backup_retention_period     = 3
  performance_insights_enabled = false

  # Store generated password in Secrets Manager
  manage_master_user_password = true

  depends_on = [module.vpc, module.ecs]
}

# =============================================================================
# ElastiCache Redis
# =============================================================================
module "elasticache" {
  source = "../../modules/elasticache"

  project_name    = var.project_name
  environment     = var.environment
  vpc_id          = module.vpc.vpc_id
  subnet_ids      = module.vpc.data_subnet_ids
  app_sg_id       = module.ecs.app_security_group_id

  node_type       = var.redis_node_type
  num_cache_nodes = var.redis_num_nodes
  engine_version  = "7.0"

  # Single-node cluster in dev (no replication group overhead)
  cluster_mode_enabled = false
  automatic_failover   = false

  depends_on = [module.vpc, module.ecs]
}

# =============================================================================
# ECS Fargate Cluster + Service
# =============================================================================
module "ecs" {
  source = "../../modules/ecs"

  project_name  = var.project_name
  environment   = var.environment
  vpc_id        = module.vpc.vpc_id
  subnet_ids    = module.vpc.private_subnet_ids

  # Image & sizing
  app_image  = var.app_image
  app_port   = var.app_port
  app_cpu    = var.app_cpu
  app_memory = var.app_memory
  app_count  = var.app_count

  # IAM roles provisioned by the iam module
  execution_role_arn = module.iam.ecs_task_execution_role_arn
  task_role_arn      = module.iam.ecs_task_role_arn

  # Routing
  alb_target_group_arn = module.alb.target_group_arn
  alb_security_group_id = module.alb.security_group_id

  # Secrets injected into the container environment from Secrets Manager
  secrets = [
    {
      name      = "DB_PASSWORD"
      valueFrom = module.rds.db_secret_arn
    },
    {
      name      = "REDIS_AUTH_TOKEN"
      valueFrom = module.elasticache.auth_token_secret_arn
    }
  ]

  # Environment variables (non-secret)
  environment_variables = [
    { name = "NODE_ENV",     value = "development" },
    { name = "PORT",         value = tostring(var.app_port) },
    { name = "DB_HOST",      value = module.rds.db_endpoint },
    { name = "DB_NAME",      value = var.db_name },
    { name = "REDIS_HOST",   value = module.elasticache.redis_endpoint },
    { name = "ASSETS_BUCKET", value = module.s3.assets_bucket_id },
  ]

  # Auto-scaling: scale between 1-3 tasks in dev
  autoscaling_min_capacity = 1
  autoscaling_max_capacity = 3
  autoscaling_cpu_threshold = 70

  depends_on = [module.vpc, module.alb, module.iam]
}

# =============================================================================
# CloudWatch Monitoring & Alerting
# =============================================================================
module "cloudwatch" {
  source = "../../modules/cloudwatch"

  project_name  = var.project_name
  environment   = var.environment
  aws_region    = var.aws_region

  ecs_cluster_name  = module.ecs.cluster_name
  ecs_service_name  = module.ecs.service_name
  rds_identifier    = module.rds.db_identifier
  alb_arn_suffix    = module.alb.alb_arn_suffix
  target_group_arn_suffix = module.alb.target_group_arn_suffix

  # Relaxed thresholds in dev to avoid noisy alerts
  cpu_alarm_threshold    = 85
  memory_alarm_threshold = 85
  rds_cpu_threshold      = 90
  alb_5xx_threshold      = 50

  # SNS topic ARN for alarm notifications — leave empty to skip in dev
  alarm_sns_topic_arn = ""

  log_retention_days = 7   # short retention keeps dev costs low

  depends_on = [module.ecs, module.rds, module.alb]
}

// Updated: 2024-05-21

// Updated: 2024-08-15

// Updated: 2024-08-16

// Updated: 2024-09-12

// Updated: 2025-02-05

// Updated: 2025-02-24

// Updated: 2025-06-12

// Updated: 2025-07-02

// Updated: 2025-09-11

// Updated: 2025-10-21

// Updated: 2025-11-27

// Updated: 2026-01-01

// Updated: 2026-01-05

// Updated: 2026-01-13

// Updated: 2026-02-02

// Updated: 2026-02-11
