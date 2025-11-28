variable "name_prefix" { type = string }
variable "vpc_id" { type = string }
variable "data_subnet_ids" { type = list(string) }
variable "allowed_security_group_ids" { type = list(string); default = [] }
variable "allowed_cidr_blocks" { type = list(string); default = [] }
variable "db_name" { type = string; default = "appdb" }
variable "db_username" { type = string; default = "appuser" }
variable "postgres_version" { type = string; default = "15.4" }
variable "instance_class" { type = string; default = "db.t3.micro" }
variable "allocated_storage" { type = number; default = 20 }
variable "max_allocated_storage" { type = number; default = 100 }
variable "multi_az" { type = bool; default = false }
variable "backup_retention_days" { type = number; default = 7 }
variable "environment" { type = string; default = "dev" }
variable "kms_key_id" { type = string; default = null }
variable "alarm_sns_arns" { type = list(string); default = [] }
variable "tags" { type = map(string); default = {} }

// Updated: 2024-07-09

// Updated: 2024-08-23

// Updated: 2024-08-26

// Updated: 2025-04-15

// Updated: 2025-04-15

// Updated: 2025-08-28

// Updated: 2025-10-15

// Updated: 2025-11-28
