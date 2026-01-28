# =============================================================================
# Dev Environment - Outputs
# Expose key infrastructure values for use in CI/CD pipelines, scripts,
# and cross-environment references.
# =============================================================================

# ----- VPC -----
output "vpc_id" {
  description = "VPC ID"
  value       = module.vpc.vpc_id
}

output "public_subnet_ids" {
  description = "Public subnet IDs (ALB, NAT)"
  value       = module.vpc.public_subnet_ids
}

output "private_subnet_ids" {
  description = "Private subnet IDs (ECS tasks)"
  value       = module.vpc.private_subnet_ids
}

output "data_subnet_ids" {
  description = "Data subnet IDs (RDS, ElastiCache)"
  value       = module.vpc.data_subnet_ids
}

# ----- ALB -----
output "alb_dns_name" {
  description = "Public DNS name of the Application Load Balancer"
  value       = module.alb.alb_dns_name
}

output "alb_zone_id" {
  description = "Route53 hosted zone ID of the ALB (for alias records)"
  value       = module.alb.alb_zone_id
}

output "app_url" {
  description = "Application URL — use for smoke tests in CI"
  value       = "http://${module.alb.alb_dns_name}"
}

# ----- ECS -----
output "ecs_cluster_name" {
  description = "ECS cluster name"
  value       = module.ecs.cluster_name
}

output "ecs_service_name" {
  description = "ECS service name"
  value       = module.ecs.service_name
}

output "ecs_task_definition_arn" {
  description = "Latest active ECS task definition ARN"
  value       = module.ecs.task_definition_arn
}

# ----- RDS -----
output "rds_endpoint" {
  description = "RDS instance endpoint (host:port)"
  value       = module.rds.db_endpoint
  sensitive   = true
}

output "rds_identifier" {
  description = "RDS instance identifier"
  value       = module.rds.db_identifier
}

output "rds_secret_arn" {
  description = "Secrets Manager ARN storing the DB master password"
  value       = module.rds.db_secret_arn
  sensitive   = true
}

# ----- ElastiCache -----
output "redis_endpoint" {
  description = "Redis cluster endpoint"
  value       = module.elasticache.redis_endpoint
  sensitive   = true
}

# ----- S3 -----
output "assets_bucket_id" {
  description = "S3 assets bucket name"
  value       = module.s3.assets_bucket_id
}

output "logs_bucket_id" {
  description = "S3 logs bucket name"
  value       = module.s3.logs_bucket_id
}

# ----- IAM -----
output "ecs_task_execution_role_arn" {
  description = "ECS task execution IAM role ARN"
  value       = module.iam.ecs_task_execution_role_arn
}

output "ecs_task_role_arn" {
  description = "ECS task IAM role ARN"
  value       = module.iam.ecs_task_role_arn
}

output "ci_deploy_role_arn" {
  description = "CI/CD deploy IAM role ARN — used by GitHub Actions"
  value       = module.iam.ci_deploy_role_arn
}

// Updated: 2024-06-28

// Updated: 2024-08-01

// Updated: 2024-09-18

// Updated: 2024-09-25

// Updated: 2024-11-05

// Updated: 2025-01-13

// Updated: 2025-10-17

// Updated: 2026-01-26

// Updated: 2026-01-28
