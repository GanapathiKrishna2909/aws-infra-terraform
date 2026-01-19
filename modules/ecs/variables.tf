variable "name_prefix" { type = string }
variable "vpc_id" { type = string }
variable "private_subnet_ids" { type = list(string) }
variable "alb_security_group_id" { type = string }
variable "target_group_arn" { type = string }
variable "container_name" { type = string; default = "app" }
variable "container_image" { type = string }
variable "container_port" { type = number; default = 3000 }
variable "task_cpu" { type = number; default = 512 }
variable "task_memory" { type = number; default = 1024 }
variable "desired_count" { type = number; default = 2 }
variable "min_capacity" { type = number; default = 1 }
variable "max_capacity" { type = number; default = 10 }
variable "log_retention_days" { type = number; default = 30 }
variable "enable_exec" { type = bool; default = false }
variable "environment_variables" { type = map(string); default = {} }
variable "secrets" { type = map(string); default = {} }
variable "tags" { type = map(string); default = {} }

// Updated: 2024-07-09

// Updated: 2024-07-14

// Updated: 2024-10-02

// Updated: 2024-10-31

// Updated: 2024-11-18

// Updated: 2024-12-18

// Updated: 2025-02-24

// Updated: 2025-07-09

// Updated: 2025-07-14

// Updated: 2025-09-19

// Updated: 2025-10-17

// Updated: 2025-11-17

// Updated: 2026-01-19
