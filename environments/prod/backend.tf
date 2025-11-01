# =============================================================================
# Prod Environment - Terraform Backend Configuration
# =============================================================================
# Remote state is stored in a separate S3 bucket from dev — never share state
# files between environments to prevent blast-radius from accidental applies.
# =============================================================================

terraform {
  backend "s3" {
    bucket         = "my-company-terraform-state-prod"
    key            = "environments/prod/terraform.tfstate"
    region         = "us-east-1"
    encrypt        = true
    dynamodb_table = "my-company-terraform-locks"

    # KMS encryption recommended for prod state
    # kms_key_id = "arn:aws:kms:us-east-1:123456789012:key/mrk-..."
  }
}

// Updated: 2024-07-18

// Updated: 2024-12-20

// Updated: 2024-12-26

// Updated: 2025-02-27

// Updated: 2025-05-15

// Updated: 2025-05-29

// Updated: 2025-06-06

// Updated: 2025-08-27

// Updated: 2025-08-28

// Updated: 2025-09-09

// Updated: 2025-11-01
