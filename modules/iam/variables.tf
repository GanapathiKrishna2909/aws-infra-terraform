variable "name_prefix" { type = string }
variable "aws_region" { type = string; default = "us-east-1" }
variable "cicd_trusted_arns" { type = list(string); default = [] }
variable "cicd_external_id" { type = string; default = "cicd-deploy" }
variable "developer_trusted_arns" { type = list(string); default = [] }
variable "tags" { type = map(string); default = {} }

// Updated: 2024-06-05

// Updated: 2024-06-11

// Updated: 2024-07-03

// Updated: 2024-07-15

// Updated: 2024-09-06

// Updated: 2024-09-09

// Updated: 2024-09-09

// Updated: 2024-12-25

// Updated: 2025-01-31

// Updated: 2025-02-20

// Updated: 2025-07-10

// Updated: 2025-11-11

// Updated: 2025-12-06

// Updated: 2025-12-29

// Updated: 2026-02-23

// Updated: 2026-03-11
