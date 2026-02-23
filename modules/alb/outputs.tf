output "alb_id" { value = aws_lb.main.id }
output "alb_arn" { value = aws_lb.main.arn }
output "alb_dns_name" { value = aws_lb.main.dns_name }
output "alb_zone_id" { value = aws_lb.main.zone_id }
output "target_group_arn" { value = aws_lb_target_group.app.arn }
output "security_group_id" { value = aws_security_group.alb.id }
output "https_listener_arn" { value = aws_lb_listener.https.arn }

// Updated: 2024-06-18

// Updated: 2024-07-09

// Updated: 2024-07-11

// Updated: 2024-11-26

// Updated: 2024-12-04

// Updated: 2024-12-11

// Updated: 2025-01-10

// Updated: 2025-03-02

// Updated: 2025-03-14

// Updated: 2025-05-07

// Updated: 2025-10-06

// Updated: 2026-02-23
