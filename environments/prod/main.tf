# =============================================================================
# Prod Environment - Root Configuration
# Production-grade settings: multi-AZ RDS, Redis cluster mode, 3-AZ ECS,
# deletion protection ON, final snapshots, VPC flow logs, tighter alerts.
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

  # Three NAT gateways — one per AZ for true HA ($~96/month, worth it in prod)
  single_nat_gateway = false

  # Public subnets (one per AZ)
  public_subnet_cidrs = [
    cidrsubnet(var.vpc_cidr, 4, 0),
    cidrsubnet(var.vpc_cidr, 4, 1),
    cidrsubnet(var.vpc_cidr, 4, 2),
  ]

  # Private subnets (one per AZ)
  private_subnet_cidrs = [
    cidrsubnet(var.vpc_cidr, 4, 4),
    cidrsubnet(var.vpc_cidr, 4, 5),
    cidrsubnet(var.vpc_cidr, 4, 6),
  ]

  # Data subnets (one per AZ)
  data_subnet_cidrs = [
    cidrsubnet(var.vpc_cidr, 4, 8),
    cidrsubnet(var.vpc_cidr, 4, 9),
    cidrsubnet(var.vpc_cidr, 4, 10),
  ]

  # VPC flow logs required for security auditing
  enable_vpc_flow_logs     = true
  flow_logs_retention_days = 90
  enable_dns_hostnames     = true
  enable_dns_support       = true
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

  secret_arns = [
    "arn:aws:secretsmanager:${var.aws_region}:${var.aws_account_id}:secret:${var.project_name}/${var.environment}/*"
  ]

  ci_trusted_principal_arns = var.github_actions_role_arn != "" ? [var.github_actions_role_arn] : []
}

# =============================================================================
# S3 Buckets
# =============================================================================
module "s3" {
  source = "../../modules/s3"

  project_name       = var.project_name
  environment        = var.environment
  aws_account_id     = var.aws_account_id
  assets_bucket_name = var.s3_assets_bucket_name

  # Prod: longer lifecycle, cross-region replication for disaster recovery
  logs_retention_days      = 365
  uploads_retention_days   = 730
  enable_cross_region_repl = true
  replication_region       = "us-west-2"

  # Versioning is mandatory in prod
  enable_versioning = true

  # Object lock prevents accidental deletion of compliance data
  enable_object_lock = true
}

# =============================================================================
# Application Load Balancer
# =============================================================================
module "alb" {
  source = "../../modules/alb"

  project_name      = var.project_name
  environment       = var.environment
  vpc_id            = module.vpc.vpc_id
  public_subnet_ids = module.vpc.public_subnet_ids
  app_port          = var.app_port

  # HTTPS is mandatory in prod; HTTP listener redirects to HTTPS
  acm_certificate_arn  = var.acm_certificate_arn
  enable_http_redirect = true

  # Restrict ALB access to known IP ranges in prod (CloudFront, corporate VPN)
  allowed_cidr_blocks = ["0.0.0.0/0"]   # tighten per your WAF / CloudFront setup

  # Deletion protection prevents accidental ALB deletion
  enable_deletion_protection = true

  # Access logs for compliance
  access_logs_bucket = module.s3.logs_bucket_id

  depends_on = [module.vpc, module.s3]
}

# =============================================================================
# RDS PostgreSQL — Multi-AZ, deletion protected, final snapshot required
# =============================================================================
module "rds" {
  source = "../../modules/rds"

  project_name = var.project_name
  environment  = var.environment
  vpc_id       = module.vpc.vpc_id
  subnet_ids   = module.vpc.data_subnet_ids
  app_sg_id    = module.ecs.app_security_group_id

  db_instance_class     = var.db_instance_class
  db_name               = var.db_name
  db_username           = var.db_username
  engine_version        = "15.4"
  allocated_storage     = var.db_allocated_storage
  max_allocated_storage = var.db_max_allocated_storage

  # Prod HA settings
  multi_az                     = true
  skip_final_snapshot          = false
  final_snapshot_identifier    = "${var.project_name}-${var.environment}-final-snapshot"
  deletion_protection          = true
  backup_retention_period      = 35    # keep 35 daily snapshots
  backup_window                = "03:00-04:00"
  maintenance_window           = "Mon:04:00-Mon:05:00"
  performance_insights_enabled = true
  performance_insights_retention_period = 731   # 2 years

  # Encryption at rest
  storage_encrypted = true

  # Manage master password via Secrets Manager rotation
  manage_master_user_password = true

  depends_on = [module.vpc, module.ecs]
}

# =============================================================================
# ElastiCache Redis — Cluster mode with replication for HA
# =============================================================================
module "elasticache" {
  source = "../../modules/elasticache"

  project_name = var.project_name
  environment  = var.environment
  vpc_id       = module.vpc.vpc_id
  subnet_ids   = module.vpc.data_subnet_ids
  app_sg_id    = module.ecs.app_security_group_id

  node_type   = var.redis_node_type
  engine_version = "7.0"

  # Cluster mode with multiple shards + replicas for HA
  cluster_mode_enabled     = true
  num_node_groups          = var.redis_num_shards
  replicas_per_node_group  = var.redis_replicas_per_shard
  automatic_failover       = true

  # In-transit and at-rest encryption
  transit_encryption_enabled = true
  at_rest_encryption_enabled = true

  # Automated maintenance window (off-peak)
  maintenance_window = "sun:05:00-sun:06:00"
  snapshot_window    = "04:00-05:00"
  snapshot_retention_limit = 7

  depends_on = [module.vpc, module.ecs]
}

# =============================================================================
# ECS Fargate — Production cluster with auto-scaling and circuit breaker
# =============================================================================
module "ecs" {
  source = "../../modules/ecs"

  project_name = var.project_name
  environment  = var.environment
  vpc_id       = module.vpc.vpc_id
  subnet_ids   = module.vpc.private_subnet_ids

  app_image  = var.app_image
  app_port   = var.app_port
  app_cpu    = var.app_cpu
  app_memory = var.app_memory
  app_count  = var.app_count

  execution_role_arn    = module.iam.ecs_task_execution_role_arn
  task_role_arn         = module.iam.ecs_task_role_arn

  alb_target_group_arn  = module.alb.target_group_arn
  alb_security_group_id = module.alb.security_group_id

  # Enable deployment circuit breaker with automatic rollback in prod
  enable_deployment_circuit_breaker = true
  enable_deployment_rollback        = true

  # Rolling deployment: max 200% during update, min 100% ensures no downtime
  deployment_maximum_percent         = 200
  deployment_minimum_healthy_percent = 100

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

  environment_variables = [
    { name = "NODE_ENV",      value = "production" },
    { name = "PORT",          value = tostring(var.app_port) },
    { name = "DB_HOST",       value = module.rds.db_endpoint },
    { name = "DB_NAME",       value = var.db_name },
    { name = "REDIS_HOST",    value = module.elasticache.redis_endpoint },
    { name = "ASSETS_BUCKET", value = module.s3.assets_bucket_id },
  ]

  # Production auto-scaling — scale between 3-20 tasks on CPU metric
  autoscaling_min_capacity  = var.autoscaling_min_capacity
  autoscaling_max_capacity  = var.autoscaling_max_capacity
  autoscaling_cpu_threshold = var.autoscaling_cpu_threshold

  depends_on = [module.vpc, module.alb, module.iam]
}

# =============================================================================
# CloudWatch — Tighter alarms and longer log retention for production
# =============================================================================
module "cloudwatch" {
  source = "../../modules/cloudwatch"

  project_name = var.project_name
  environment  = var.environment
  aws_region   = var.aws_region

  ecs_cluster_name        = module.ecs.cluster_name
  ecs_service_name        = module.ecs.service_name
  rds_identifier          = module.rds.db_identifier
  alb_arn_suffix          = module.alb.alb_arn_suffix
  target_group_arn_suffix = module.alb.target_group_arn_suffix

  # Tighter production thresholds
  cpu_alarm_threshold    = 70
  memory_alarm_threshold = 75
  rds_cpu_threshold      = 75
  alb_5xx_threshold      = 10   # alert on 10 5xx errors per minute in prod

  # Page on-call via SNS when alarms fire
  alarm_sns_topic_arn = var.alarm_sns_topic_arn

  # 1-year log retention for compliance
  log_retention_days = 365

  depends_on = [module.ecs, module.rds, module.alb]
}

// Updated: 2024-09-25

// Updated: 2024-10-28

// Updated: 2025-02-06

// Updated: 2025-04-24

// Updated: 2025-05-05

// Updated: 2025-05-06

// Updated: 2025-06-16

// Updated: 2026-01-09

// Updated: 2026-01-20

// Updated: 2026-02-03

// Updated: 2026-03-11
