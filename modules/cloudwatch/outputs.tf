output "sns_topic_arn" { value = aws_sns_topic.alerts.arn }
output "application_log_group" { value = aws_cloudwatch_log_group.application.name }
output "access_log_group" { value = aws_cloudwatch_log_group.access.name }
output "dashboard_url" { value = "https://console.aws.amazon.com/cloudwatch/home#dashboards:name=${aws_cloudwatch_dashboard.main.dashboard_name}" }

// Updated: 2024-07-04

// Updated: 2024-11-20

// Updated: 2024-12-20

// Updated: 2025-05-20

// Updated: 2025-06-26

// Updated: 2025-08-20

// Updated: 2025-09-19

// Updated: 2025-10-18

// Updated: 2025-11-14

// Updated: 2026-01-22
