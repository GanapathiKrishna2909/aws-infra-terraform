# =============================================================================
# Dev Environment - Terraform Backend Configuration
# =============================================================================
# Remote state is stored in S3 with DynamoDB locking.
# Bootstrap this bucket manually once before first `terraform init`.
# =============================================================================

terraform {
  backend "s3" {
    bucket         = "my-company-terraform-state-dev"
    key            = "environments/dev/terraform.tfstate"
    region         = "us-east-1"
    encrypt        = true
    dynamodb_table = "my-company-terraform-locks"

    # Optional: KMS key for state encryption
    # kms_key_id = "arn:aws:kms:us-east-1:123456789012:key/mrk-..."
  }
}

// Updated: 2024-09-27

// Updated: 2024-12-11

// Updated: 2024-12-11

// Updated: 2025-03-19

// Updated: 2025-05-08

// Updated: 2025-05-20

// Updated: 2025-06-30

// Updated: 2025-10-22

// Updated: 2025-11-16

// Updated: 2025-12-01

// Updated: 2026-01-09

// Updated: 2026-01-29

// Updated: 2026-03-11
