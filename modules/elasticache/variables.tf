variable "name_prefix" { type = string }
variable "vpc_id" { type = string }
variable "data_subnet_ids" { type = list(string) }
variable "allowed_security_group_ids" { type = list(string); default = [] }
variable "allowed_cidr_blocks" { type = list(string); default = [] }
variable "node_type" { type = string; default = "cache.t3.micro" }
variable "num_cache_nodes" { type = number; default = 1 }
variable "auth_token" { type = string; default = null; sensitive = true }
variable "snapshot_retention_limit" { type = number; default = 1 }
variable "environment" { type = string; default = "dev" }
variable "alarm_sns_arns" { type = list(string); default = [] }
variable "tags" { type = map(string); default = {} }

// Updated: 2024-10-04

// Updated: 2025-01-10

// Updated: 2025-04-10

// Updated: 2025-07-29

// Updated: 2026-01-22
