################################################################################
# ElastiCache Redis Module
# Creates: Redis replication group, subnet group, security group
################################################################################

resource "aws_elasticache_subnet_group" "main" {
  name        = "${var.name_prefix}-cache-subnet"
  description = "Subnet group for ${var.name_prefix} Redis"
  subnet_ids  = var.data_subnet_ids
  tags        = var.tags
}

resource "aws_security_group" "redis" {
  name        = "${var.name_prefix}-redis-sg"
  description = "Security group for ElastiCache Redis"
  vpc_id      = var.vpc_id

  ingress {
    description     = "Redis from ECS tasks"
    from_port       = 6379
    to_port         = 6379
    protocol        = "tcp"
    security_groups = var.allowed_security_group_ids
  }

  ingress {
    description = "Redis from private subnets"
    from_port   = 6379
    to_port     = 6379
    protocol    = "tcp"
    cidr_blocks = var.allowed_cidr_blocks
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = merge(var.tags, { Name = "${var.name_prefix}-redis-sg" })
  lifecycle { create_before_destroy = true }
}

resource "aws_elasticache_parameter_group" "main" {
  name        = "${var.name_prefix}-redis-params"
  family      = "redis7"
  description = "Custom parameters for ${var.name_prefix} Redis"

  parameter {
    name  = "maxmemory-policy"
    value = "allkeys-lru"
  }
  parameter {
    name  = "notify-keyspace-events"
    value = ""
  }

  tags = var.tags
  lifecycle { create_before_destroy = true }
}

resource "aws_elasticache_replication_group" "main" {
  replication_group_id = "${var.name_prefix}-redis"
  description          = "Redis cluster for ${var.name_prefix}"

  node_type               = var.node_type
  num_cache_clusters      = var.num_cache_nodes
  automatic_failover_enabled = var.num_cache_nodes > 1
  multi_az_enabled        = var.num_cache_nodes > 1

  engine_version          = "7.1"
  parameter_group_name    = aws_elasticache_parameter_group.main.name
  subnet_group_name       = aws_elasticache_subnet_group.main.name
  security_group_ids      = [aws_security_group.redis.id]
  port                    = 6379

  at_rest_encryption_enabled = true
  transit_encryption_enabled = true
  auth_token                  = var.auth_token

  maintenance_window       = "sun:05:00-sun:06:00"
  snapshot_window          = "04:00-05:00"
  snapshot_retention_limit = var.snapshot_retention_limit

  apply_immediately = var.environment != "prod"
  auto_minor_version_upgrade = true

  log_delivery_configuration {
    destination      = aws_cloudwatch_log_group.redis.name
    destination_type = "cloudwatch-logs"
    log_format       = "json"
    log_type         = "slow-log"
  }

  tags = merge(var.tags, { Name = "${var.name_prefix}-redis" })
}

resource "aws_cloudwatch_log_group" "redis" {
  name              = "/elasticache/${var.name_prefix}/redis"
  retention_in_days = 14
  tags              = var.tags
}

resource "aws_cloudwatch_metric_alarm" "redis_cpu" {
  alarm_name          = "${var.name_prefix}-redis-cpu-high"
  comparison_operator = "GreaterThanThreshold"
  evaluation_periods  = 2
  metric_name         = "EngineCPUUtilization"
  namespace           = "AWS/ElastiCache"
  period              = 300
  statistic           = "Average"
  threshold           = 70
  alarm_actions       = var.alarm_sns_arns

  dimensions = {
    ReplicationGroupId = aws_elasticache_replication_group.main.id
  }

  tags = var.tags
}

// Updated: 2024-07-31

// Updated: 2025-01-15

// Updated: 2025-03-08

// Updated: 2025-08-07

// Updated: 2025-08-13

// Updated: 2025-12-15

// Updated: 2026-02-19

// Updated: 2026-02-19

// Updated: 2026-03-12
