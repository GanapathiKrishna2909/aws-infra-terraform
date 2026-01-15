# =============================================================================
# Prod Environment - Input Variables
# =============================================================================

variable "aws_region" {
  description = "AWS region to deploy resources into"
  type        = string
  default     = "us-east-1"
}

variable "aws_account_id" {
  description = "AWS account ID"
  type        = string
}

variable "project_name" {
  description = "Short project identifier — prefix for all resource names"
  type        = string
  default     = "myapp"
}

variable "environment" {
  description = "Deployment environment name"
  type        = string
  default     = "prod"
}

# ----- VPC -----
variable "vpc_cidr" {
  description = "CIDR block for the VPC"
  type        = string
  default     = "10.1.0.0/16"
}

variable "availability_zones" {
  description = "List of AZs — use 3 in prod for resilience"
  type        = list(string)
  default     = ["us-east-1a", "us-east-1b", "us-east-1c"]
}

# ----- ECS -----
variable "app_image" {
  description = "Full ECR image URI (name:tag) to deploy"
  type        = string
}

variable "app_port" {
  description = "Port the application container listens on"
  type        = number
  default     = 3000
}

variable "app_cpu" {
  description = "Fargate vCPU units (1024 = 1 vCPU)"
  type        = number
  default     = 1024
}

variable "app_memory" {
  description = "Fargate memory in MiB"
  type        = number
  default     = 2048
}

variable "app_count" {
  description = "Desired number of running ECS tasks"
  type        = number
  default     = 3
}

# ----- RDS -----
variable "db_instance_class" {
  description = "RDS instance type"
  type        = string
  default     = "db.r6g.large"
}

variable "db_name" {
  description = "Initial database name"
  type        = string
  default     = "appdb"
}

variable "db_username" {
  description = "Database master username"
  type        = string
  default     = "appuser"
  sensitive   = true
}

variable "db_allocated_storage" {
  description = "Initial RDS storage in GB"
  type        = number
  default     = 100
}

variable "db_max_allocated_storage" {
  description = "Maximum autoscaled RDS storage in GB"
  type        = number
  default     = 1000
}

# ----- ElastiCache -----
variable "redis_node_type" {
  description = "ElastiCache node type"
  type        = string
  default     = "cache.r6g.large"
}

variable "redis_num_shards" {
  description = "Number of shards (node groups) in cluster mode"
  type        = number
  default     = 2
}

variable "redis_replicas_per_shard" {
  description = "Replica nodes per shard for failover"
  type        = number
  default     = 1
}

# ----- S3 -----
variable "s3_assets_bucket_name" {
  description = "Name of the S3 assets bucket (leave empty for auto-generated)"
  type        = string
  default     = ""
}

# ----- ACM -----
variable "acm_certificate_arn" {
  description = "ARN of the ACM certificate for HTTPS on the ALB (required in prod)"
  type        = string
}

# ----- Auto-scaling -----
variable "autoscaling_min_capacity" {
  description = "Minimum number of ECS tasks when scaling in"
  type        = number
  default     = 3
}

variable "autoscaling_max_capacity" {
  description = "Maximum number of ECS tasks when scaling out"
  type        = number
  default     = 20
}

variable "autoscaling_cpu_threshold" {
  description = "CPU utilisation % that triggers scale-out"
  type        = number
  default     = 60
}

# ----- Alerting -----
variable "alarm_sns_topic_arn" {
  description = "SNS topic ARN for CloudWatch alarm notifications"
  type        = string
  default     = ""
}

# ----- CI/CD -----
variable "github_actions_role_arn" {
  description = "ARN of the GitHub Actions OIDC IAM role"
  type        = string
  default     = ""
}

# ----- Tags -----
variable "extra_tags" {
  description = "Additional tags to merge onto every resource"
  type        = map(string)
  default     = {}
}

// Updated: 2024-08-13

// Updated: 2024-09-11

// Updated: 2024-10-10

// Updated: 2024-12-04

// Updated: 2025-01-11

// Updated: 2025-03-12

// Updated: 2025-04-04

// Updated: 2025-05-23

// Updated: 2025-06-26

// Updated: 2025-06-30

// Updated: 2025-07-16

// Updated: 2025-08-05

// Updated: 2025-10-03

// Updated: 2026-01-15
