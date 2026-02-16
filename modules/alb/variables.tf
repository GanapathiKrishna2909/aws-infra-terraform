variable "name_prefix" { type = string }
variable "vpc_id" { type = string }
variable "public_subnet_ids" { type = list(string) }
variable "certificate_arn" { type = string }
variable "target_port" { type = number; default = 3000 }
variable "health_check_path" { type = string; default = "/health" }
variable "access_logs_bucket" { type = string; default = "" }
variable "enable_deletion_protection" { type = bool; default = false }
variable "alarm_sns_arns" { type = list(string); default = [] }
variable "tags" { type = map(string); default = {} }

// Updated: 2024-06-13

// Updated: 2024-07-04

// Updated: 2024-11-15

// Updated: 2025-01-10

// Updated: 2025-02-18

// Updated: 2025-02-27

// Updated: 2025-04-15

// Updated: 2025-07-10

// Updated: 2025-09-26

// Updated: 2025-10-09

// Updated: 2025-10-10

// Updated: 2025-12-29

// Updated: 2026-02-16
