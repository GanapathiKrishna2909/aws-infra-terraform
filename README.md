# AWS Infrastructure as Code (Terraform)

Production-grade AWS infrastructure using Terraform modules. Supports dev and prod environments with VPC, ECS Fargate, RDS PostgreSQL, ElastiCache Redis, Application Load Balancer, S3, CloudWatch, and IAM.

## Architecture

```
                          ┌─────────────────────────────────────────┐
                          │              AWS Region                  │
  Internet ──────────────▶│                                          │
                          │   ┌─────────────────────────────────┐   │
                          │   │           VPC                    │   │
                          │   │                                  │   │
                          │   │  Public Subnets (AZ-a, AZ-b)    │   │
                          │   │  ┌─────────────┐  ┌──────────┐  │   │
  HTTPS:443 ─────────────▶│   │  │     ALB     │  │ NAT GW   │  │   │
                          │   │  └──────┬──────┘  └──────────┘  │   │
                          │   │         │                        │   │
                          │   │  Private Subnets (AZ-a, AZ-b)   │   │
                          │   │  ┌──────▼──────┐                │   │
                          │   │  │ ECS Fargate │                │   │
                          │   │  │  (Services) │                │   │
                          │   │  └──────┬──────┘                │   │
                          │   │         │                        │   │
                          │   │  Data Subnets (AZ-a, AZ-b)      │   │
                          │   │  ┌──────▼──────┐  ┌──────────┐  │   │
                          │   │  │    RDS PG   │  │  Redis   │  │   │
                          │   │  │  (Multi-AZ) │  │ Cluster  │  │   │
                          │   │  └─────────────┘  └──────────┘  │   │
                          │   │                                  │   │
                          │   └─────────────────────────────────┘   │
                          │                                          │
                          │   S3 (Assets/Backups)  CloudWatch        │
                          └─────────────────────────────────────────┘
```

## Modules

| Module | Description |
|--------|-------------|
| `vpc` | VPC with public/private/data subnets, NAT gateway, routing |
| `ecs` | ECS Fargate cluster, task definitions, services, auto-scaling |
| `rds` | RDS PostgreSQL Multi-AZ with automated backups |
| `elasticache` | Redis cluster with failover |
| `alb` | Application Load Balancer with HTTPS, SSL termination |
| `s3` | S3 buckets with versioning, lifecycle, and encryption |
| `cloudwatch` | Dashboards, alarms, log groups, metric filters |
| `iam` | IAM roles, policies for ECS, RDS, and CI/CD |

## Environments

- `environments/dev` — Development environment (smaller instances, single AZ options)
- `environments/prod` — Production environment (Multi-AZ, larger instances, backups)

## Getting Started

### Prerequisites

```bash
terraform >= 1.7.0
AWS CLI >= 2.x
aws-vault or AWS credentials configured
```

### Deploy

```bash
cd environments/dev
terraform init -backend-config=backend.tf
terraform plan -var-file=terraform.tfvars
terraform apply -var-file=terraform.tfvars
```

### Destroy

```bash
cd environments/dev
terraform destroy -var-file=terraform.tfvars
```

## State Management

Remote state is stored in S3 with DynamoDB locking. See `backend.tf` in each environment.

## CI/CD

GitHub Actions workflow in `.github/workflows/terraform.yml`:
- **Pull Request**: `terraform plan` with diff posted as PR comment
- **Merge to main**: `terraform apply` auto-applied

## Security

- All subnets follow least-privilege networking
- RDS and ElastiCache are in isolated data subnets
- All data at rest encrypted with KMS
- All data in transit uses TLS
- IAM roles follow least-privilege principle
- Security groups are restrictive by default

## License

MIT

// Updated: 2024-06-29

// Updated: 2024-07-04

// Updated: 2024-09-02

// Updated: 2025-02-06

// Updated: 2025-03-12

// Updated: 2025-04-23

// Updated: 2025-05-05

// Updated: 2025-06-05

// Updated: 2025-06-06

// Updated: 2025-07-08

// Updated: 2025-07-14

// Updated: 2025-07-16

// Updated: 2025-10-29

// Updated: 2025-11-21

// Updated: 2026-01-26

// Updated: 2026-03-05

// Updated: 2026-03-12
