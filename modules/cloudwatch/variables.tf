variable "name_prefix" { type = string }
variable "aws_region" { type = string; default = "us-east-1" }
variable "log_retention_days" { type = number; default = 30 }
variable "alert_emails" { type = list(string); default = [] }
variable "error_threshold" { type = number; default = 10 }
variable "ecs_cluster_name" { type = string; default = "" }
variable "ecs_service_name" { type = string; default = "" }
variable "alb_arn_suffix" { type = string; default = "" }
variable "rds_identifier" { type = string; default = "" }
variable "tags" { type = map(string); default = {} }

// Updated: 2024-07-30

// Updated: 2024-07-31

// Updated: 2024-10-14

// Updated: 2024-10-22

// Updated: 2025-03-30

// Updated: 2025-04-24

// Updated: 2025-05-14

// Updated: 2025-07-09

// Updated: 2025-08-15

// Updated: 2025-08-29

// Updated: 2025-09-12

// Updated: 2026-01-02
