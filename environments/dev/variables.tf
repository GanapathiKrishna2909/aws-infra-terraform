# =============================================================================
# Dev Environment - Input Variables
# =============================================================================

variable "aws_region" {
  description = "AWS region to deploy resources into"
  type        = string
  default     = "us-east-1"
}

variable "aws_account_id" {
  description = "AWS account ID (used for IAM trust policies and ARN construction)"
  type        = string
}

variable "project_name" {
  description = "Short project identifier — used as a prefix in all resource names"
  type        = string
  default     = "myapp"
}

variable "environment" {
  description = "Deployment environment name"
  type        = string
  default     = "dev"
}

# ----- VPC -----
variable "vpc_cidr" {
  description = "CIDR block for the VPC"
  type        = string
  default     = "10.0.0.0/16"
}

variable "availability_zones" {
  description = "List of AZs to use for subnet distribution"
  type        = list(string)
  default     = ["us-east-1a", "us-east-1b"]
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
  description = "Fargate vCPU units for each task (1024 = 1 vCPU)"
  type        = number
  default     = 256
}

variable "app_memory" {
  description = "Fargate memory (MiB) for each task"
  type        = number
  default     = 512
}

variable "app_count" {
  description = "Desired number of running ECS tasks"
  type        = number
  default     = 1
}

# ----- RDS -----
variable "db_instance_class" {
  description = "RDS instance type"
  type        = string
  default     = "db.t3.micro"
}

variable "db_name" {
  description = "Initial database name"
  type        = string
  default     = "appdb"
}

variable "db_username" {
  description = "Database master username (stored in Secrets Manager)"
  type        = string
  default     = "appuser"
  sensitive   = true
}

# ----- ElastiCache -----
variable "redis_node_type" {
  description = "ElastiCache node type for the Redis cluster"
  type        = string
  default     = "cache.t3.micro"
}

variable "redis_num_nodes" {
  description = "Number of cache nodes in the cluster"
  type        = number
  default     = 1
}

# ----- S3 -----
variable "s3_assets_bucket_name" {
  description = "Name of the S3 bucket for static assets and uploads"
  type        = string
  default     = ""  # Falls back to <project>-<env>-assets-<account_id>
}

# ----- ACM -----
variable "acm_certificate_arn" {
  description = "ARN of the ACM certificate for HTTPS on the ALB"
  type        = string
  default     = ""  # Leave empty to use HTTP-only listener in dev
}

# ----- CI/CD -----
variable "github_actions_role_arn" {
  description = "ARN of the GitHub Actions OIDC IAM role allowed to assume ci_deploy"
  type        = string
  default     = ""
}

# ----- Tags -----
variable "extra_tags" {
  description = "Additional tags merged onto every resource"
  type        = map(string)
  default     = {}
}

// Updated: 2024-05-21

// Updated: 2024-06-07

// Updated: 2024-07-16

// Updated: 2025-02-28

// Updated: 2025-06-02

// Updated: 2025-10-21

// Updated: 2025-11-01

// Updated: 2025-12-11

// Updated: 2025-12-15

// Updated: 2025-12-24

// Updated: 2025-12-25

// Updated: 2026-01-23

// Updated: 2026-02-11

// Updated: 2026-02-18

// Updated: 2026-03-04
