variable "bucket_name" { type = string }
variable "enable_versioning" { type = bool; default = true }
variable "force_destroy" { type = bool; default = false }
variable "kms_key_id" { type = string; default = null }
variable "lifecycle_rules" {
  type = list(object({
    id      = string
    enabled = bool
    expiration_days = optional(number)
    noncurrent_version_expiration_days = optional(number)
    transitions = optional(list(object({ days = number; storage_class = string })))
  }))
  default = []
}
variable "cors_rules" {
  type = list(object({
    allowed_headers = list(string)
    allowed_methods = list(string)
    allowed_origins = list(string)
    expose_headers  = optional(list(string))
    max_age_seconds = optional(number)
  }))
  default = []
}
variable "lambda_notifications" {
  type = list(object({ lambda_arn = string; events = list(string) }))
  default = []
}
variable "tags" { type = map(string); default = {} }

// Updated: 2024-06-15

// Updated: 2024-09-12

// Updated: 2024-09-26

// Updated: 2024-12-26

// Updated: 2025-01-23

// Updated: 2025-01-31

// Updated: 2025-06-06

// Updated: 2025-07-09

// Updated: 2026-01-13

// Updated: 2026-03-04
