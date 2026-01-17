# =============================================================================
# Dev Environment - Variable Values
# =============================================================================
# Do NOT commit real secrets here. Use AWS Secrets Manager or a secrets store.
# Replace placeholder values with your real account / image details.
# =============================================================================

aws_region     = "us-east-1"
aws_account_id = "123456789012"   # <-- replace with your AWS account ID
project_name   = "myapp"
environment    = "dev"

# ----- VPC -----
vpc_cidr           = "10.0.0.0/16"
availability_zones = ["us-east-1a", "us-east-1b"]

# ----- ECS -----
app_image  = "123456789012.dkr.ecr.us-east-1.amazonaws.com/myapp:latest"
app_port   = 3000
app_cpu    = 256
app_memory = 512
app_count  = 1

# ----- RDS -----
db_instance_class = "db.t3.micro"
db_name           = "appdb_dev"
db_username       = "appuser"   # password stored in Secrets Manager

# ----- ElastiCache -----
redis_node_type = "cache.t3.micro"
redis_num_nodes = 1

# ----- S3 -----
s3_assets_bucket_name = ""   # auto-generated from project/env/account

# ----- ACM -----
acm_certificate_arn = ""   # no HTTPS in dev; use HTTP-only ALB listener

# ----- Tags -----
extra_tags = {
  Team        = "platform"
  CostCenter  = "engineering-dev"
  ManagedBy   = "terraform"
}

// Updated: 2024-07-05

// Updated: 2024-09-28

// Updated: 2024-10-22

// Updated: 2024-11-26

// Updated: 2024-12-05

// Updated: 2025-01-21

// Updated: 2025-02-18

// Updated: 2025-05-06

// Updated: 2025-05-23

// Updated: 2025-06-26

// Updated: 2025-12-30

// Updated: 2025-12-31

// Updated: 2026-01-17
