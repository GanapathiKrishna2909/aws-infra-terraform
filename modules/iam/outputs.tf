# =============================================================================
# IAM Module - Outputs
# =============================================================================

output "ecs_task_execution_role_arn" {
  description = "ARN of the ECS task execution IAM role"
  value       = aws_iam_role.ecs_task_execution.arn
}

output "ecs_task_execution_role_name" {
  description = "Name of the ECS task execution IAM role"
  value       = aws_iam_role.ecs_task_execution.name
}

output "ecs_task_role_arn" {
  description = "ARN of the ECS task IAM role"
  value       = aws_iam_role.ecs_task.arn
}

output "ecs_task_role_name" {
  description = "Name of the ECS task IAM role"
  value       = aws_iam_role.ecs_task.name
}

output "rds_monitoring_role_arn" {
  description = "ARN of the RDS enhanced monitoring IAM role"
  value       = aws_iam_role.rds_monitoring.arn
}

output "rds_monitoring_role_name" {
  description = "Name of the RDS enhanced monitoring IAM role"
  value       = aws_iam_role.rds_monitoring.name
}

output "ci_deploy_role_arn" {
  description = "ARN of the CI/CD deployment IAM role"
  value       = aws_iam_role.ci_deploy.arn
}

output "ci_deploy_role_name" {
  description = "Name of the CI/CD deployment IAM role"
  value       = aws_iam_role.ci_deploy.name
}

output "app_secrets_policy_arn" {
  description = "ARN of the policy granting access to application secrets"
  value       = aws_iam_policy.app_secrets_access.arn
}

output "ecs_task_execution_policy_arn" {
  description = "ARN of the custom ECS task execution policy"
  value       = aws_iam_policy.ecs_task_execution_custom.arn
}

// Updated: 2024-07-16

// Updated: 2024-09-26

// Updated: 2024-10-20

// Updated: 2025-06-05

// Updated: 2025-09-26

// Updated: 2025-10-09

// Updated: 2025-11-12
