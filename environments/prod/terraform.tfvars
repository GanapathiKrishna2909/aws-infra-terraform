# =============================================================================
# Prod Environment - Variable Values
# =============================================================================
# NEVER commit real secrets here. All credentials must be managed via AWS
# Secrets Manager. Replace placeholder values before applying.
# =============================================================================

aws_region     = "us-east-1"
aws_account_id = "123456789012"   # <-- replace with your AWS account ID
project_name   = "myapp"
environment    = "prod"

# ----- VPC -----
# Non-overlapping CIDR from dev (10.0.x.x) to allow VPC peering if needed
vpc_cidr           = "10.1.0.0/16"
availability_zones = ["us-east-1a", "us-east-1b", "us-east-1c"]

# ----- ECS -----
app_image  = "123456789012.dkr.ecr.us-east-1.amazonaws.com/myapp:stable"
app_port   = 3000
app_cpu    = 1024   # 1 vCPU
app_memory = 2048   # 2 GB
app_count  = 3      # 3 tasks across 3 AZs

# ----- Auto-scaling -----
autoscaling_min_capacity  = 3
autoscaling_max_capacity  = 20
autoscaling_cpu_threshold = 60

# ----- RDS -----
db_instance_class        = "db.r6g.large"
db_name                  = "appdb_prod"
db_username              = "appuser"
db_allocated_storage     = 100
db_max_allocated_storage = 1000

# ----- ElastiCache -----
redis_node_type          = "cache.r6g.large"
redis_num_shards         = 2
redis_replicas_per_shard = 1

# ----- S3 -----
s3_assets_bucket_name = ""   # auto-generated

# ----- ACM -----
# Required in prod — must be issued in us-east-1 for ALB
acm_certificate_arn = "arn:aws:acm:us-east-1:123456789012:certificate/xxxxxxxx-xxxx-xxxx-xxxx-xxxxxxxxxxxx"

# ----- Alerting -----
alarm_sns_topic_arn = "arn:aws:sns:us-east-1:123456789012:myapp-prod-alerts"

# ----- Tags -----
extra_tags = {
  Team        = "platform"
  CostCenter  = "engineering-prod"
  ManagedBy   = "terraform"
  Compliance  = "pci-dss"
}

// Updated: 2024-06-17

// Updated: 2024-08-16

// Updated: 2024-08-23

// Updated: 2024-09-02

// Updated: 2025-01-03

// Updated: 2025-01-03

// Updated: 2025-03-07

// Updated: 2025-03-12

// Updated: 2025-05-05

// Updated: 2025-06-16

// Updated: 2025-10-21

// Updated: 2025-11-28

// Updated: 2025-12-29

// Updated: 2026-01-01

// Updated: 2026-02-06

// Updated: 2026-02-18
