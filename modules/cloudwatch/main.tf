################################################################################
# CloudWatch Module — Dashboards, Log Groups, Alarms, SNS Topics
################################################################################

# ─── SNS Topic for Alerts ─────────────────────────────────────────────────────
resource "aws_sns_topic" "alerts" {
  name              = "${var.name_prefix}-alerts"
  kms_master_key_id = "alias/aws/sns"
  tags              = var.tags
}

resource "aws_sns_topic_subscription" "email" {
  count     = length(var.alert_emails)
  topic_arn = aws_sns_topic.alerts.arn
  protocol  = "email"
  endpoint  = var.alert_emails[count.index]
}

# ─── Application Log Group ────────────────────────────────────────────────────
resource "aws_cloudwatch_log_group" "application" {
  name              = "/app/${var.name_prefix}"
  retention_in_days = var.log_retention_days
  tags              = var.tags
}

resource "aws_cloudwatch_log_group" "access" {
  name              = "/app/${var.name_prefix}/access"
  retention_in_days = var.log_retention_days
  tags              = var.tags
}

# ─── Metric Filters ───────────────────────────────────────────────────────────
resource "aws_cloudwatch_log_metric_filter" "error_count" {
  name           = "${var.name_prefix}-error-count"
  pattern        = "[timestamp, requestid, level = ERROR, ...]"
  log_group_name = aws_cloudwatch_log_group.application.name

  metric_transformation {
    name          = "ErrorCount"
    namespace     = "${var.name_prefix}/Application"
    value         = "1"
    default_value = "0"
  }
}

resource "aws_cloudwatch_log_metric_filter" "warn_count" {
  name           = "${var.name_prefix}-warn-count"
  pattern        = "[timestamp, requestid, level = WARN, ...]"
  log_group_name = aws_cloudwatch_log_group.application.name

  metric_transformation {
    name          = "WarnCount"
    namespace     = "${var.name_prefix}/Application"
    value         = "1"
    default_value = "0"
  }
}

# ─── CloudWatch Alarms ────────────────────────────────────────────────────────
resource "aws_cloudwatch_metric_alarm" "app_errors_high" {
  alarm_name          = "${var.name_prefix}-application-errors-high"
  comparison_operator = "GreaterThanThreshold"
  evaluation_periods  = 2
  metric_name         = "ErrorCount"
  namespace           = "${var.name_prefix}/Application"
  period              = 60
  statistic           = "Sum"
  threshold           = var.error_threshold
  alarm_description   = "Application error rate exceeded threshold"
  treat_missing_data  = "notBreaching"
  alarm_actions       = [aws_sns_topic.alerts.arn]
  ok_actions          = [aws_sns_topic.alerts.arn]
  tags                = var.tags
}

# ─── CloudWatch Dashboard ─────────────────────────────────────────────────────
resource "aws_cloudwatch_dashboard" "main" {
  dashboard_name = "${var.name_prefix}-overview"

  dashboard_body = jsonencode({
    widgets = [
      {
        type   = "metric"
        x      = 0; y = 0; width = 12; height = 6
        properties = {
          title  = "ECS Service CPU & Memory"
          region = var.aws_region
          metrics = [
            ["AWS/ECS", "CPUUtilization", "ServiceName", var.ecs_service_name, "ClusterName", var.ecs_cluster_name, { stat = "Average", label = "CPU %" }],
            ["AWS/ECS", "MemoryUtilization", "ServiceName", var.ecs_service_name, "ClusterName", var.ecs_cluster_name, { stat = "Average", label = "Memory %" }]
          ]
          period = 300
          view   = "timeSeries"
          yAxis  = { left = { min = 0, max = 100 } }
        }
      },
      {
        type   = "metric"
        x      = 12; y = 0; width = 12; height = 6
        properties = {
          title  = "ALB Request Count & Latency"
          region = var.aws_region
          metrics = [
            ["AWS/ApplicationELB", "RequestCount", "LoadBalancer", var.alb_arn_suffix, { stat = "Sum", label = "Requests" }],
            ["AWS/ApplicationELB", "TargetResponseTime", "LoadBalancer", var.alb_arn_suffix, { stat = "p99", label = "P99 Latency" }]
          ]
          period = 60
          view   = "timeSeries"
        }
      },
      {
        type   = "metric"
        x      = 0; y = 6; width = 12; height = 6
        properties = {
          title  = "RDS CPU & Connections"
          region = var.aws_region
          metrics = [
            ["AWS/RDS", "CPUUtilization", "DBInstanceIdentifier", var.rds_identifier, { stat = "Average", label = "CPU %" }],
            ["AWS/RDS", "DatabaseConnections", "DBInstanceIdentifier", var.rds_identifier, { stat = "Average", label = "Connections" }]
          ]
          period = 300
        }
      },
      {
        type   = "metric"
        x      = 12; y = 6; width = 12; height = 6
        properties = {
          title  = "Application Errors"
          region = var.aws_region
          metrics = [
            ["${var.name_prefix}/Application", "ErrorCount", { stat = "Sum", label = "Errors" }],
            ["${var.name_prefix}/Application", "WarnCount", { stat = "Sum", label = "Warnings" }]
          ]
          period = 60
        }
      }
    ]
  })
}

// Updated: 2024-08-30

// Updated: 2024-09-20

// Updated: 2024-09-24

// Updated: 2024-09-27

// Updated: 2024-12-10

// Updated: 2024-12-18

// Updated: 2025-08-14

// Updated: 2025-12-11

// Updated: 2026-01-06

// Updated: 2026-01-13

// Updated: 2026-01-26
