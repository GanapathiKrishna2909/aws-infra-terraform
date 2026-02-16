# =============================================================================
# Prod Environment - Outputs
# =============================================================================

output "vpc_id" {
  description = "VPC ID"
  value       = module.vpc.vpc_id
}

output "public_subnet_ids" {
  description = "Public subnet IDs"
  value       = module.vpc.public_subnet_ids
}

output "private_subnet_ids" {
  description = "Private subnet IDs"
  value       = module.vpc.private_subnet_ids
}

output "data_subnet_ids" {
  description = "Data subnet IDs"
  value       = module.vpc.data_subnet_ids
}

output "alb_dns_name" {
  description = "ALB public DNS name"
  value       = module.alb.alb_dns_name
}

output "alb_zone_id" {
  description = "ALB hosted zone ID for Route53 alias records"
  value       = module.alb.alb_zone_id
}

output "app_url" {
  description = "Application HTTPS URL"
  value       = "https://${module.alb.alb_dns_name}"
}

output "ecs_cluster_name" {
  description = "ECS cluster name"
  value       = module.ecs.cluster_name
}

output "ecs_service_name" {
  description = "ECS service name"
  value       = module.ecs.service_name
}

output "ecs_task_definition_arn" {
  description = "Active ECS task definition ARN"
  value       = module.ecs.task_definition_arn
}

output "rds_endpoint" {
  description = "RDS primary endpoint"
  value       = module.rds.db_endpoint
  sensitive   = true
}

output "rds_read_replica_endpoint" {
  description = "RDS read replica endpoint (if available)"
  value       = module.rds.db_reader_endpoint
  sensitive   = true
}

output "rds_identifier" {
  description = "RDS instance identifier"
  value       = module.rds.db_identifier
}

output "rds_secret_arn" {
  description = "Secrets Manager ARN for DB credentials"
  value       = module.rds.db_secret_arn
  sensitive   = true
}

output "redis_endpoint" {
  description = "Redis cluster configuration endpoint"
  value       = module.elasticache.redis_endpoint
  sensitive   = true
}

output "assets_bucket_id" {
  description = "S3 assets bucket name"
  value       = module.s3.assets_bucket_id
}

output "logs_bucket_id" {
  description = "S3 logs bucket name"
  value       = module.s3.logs_bucket_id
}

output "ecs_task_execution_role_arn" {
  description = "ECS task execution IAM role ARN"
  value       = module.iam.ecs_task_execution_role_arn
}

output "ecs_task_role_arn" {
  description = "ECS task IAM role ARN"
  value       = module.iam.ecs_task_role_arn
}

output "ci_deploy_role_arn" {
  description = "CI/CD deploy IAM role ARN"
  value       = module.iam.ci_deploy_role_arn
}

// Updated: 2024-07-11

// Updated: 2024-07-15

// Updated: 2024-08-14

// Updated: 2024-08-15

// Updated: 2024-11-08

// Updated: 2025-03-07

// Updated: 2025-04-03

// Updated: 2025-07-16

// Updated: 2025-08-08

// Updated: 2026-02-16
