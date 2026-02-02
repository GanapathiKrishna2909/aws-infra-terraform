output "cluster_id" { value = aws_ecs_cluster.main.id }
output "cluster_name" { value = aws_ecs_cluster.main.name }
output "service_id" { value = aws_ecs_service.app.id }
output "service_name" { value = aws_ecs_service.app.name }
output "task_definition_arn" { value = aws_ecs_task_definition.app.arn }
output "task_execution_role_arn" { value = aws_iam_role.ecs_task_execution.arn }
output "task_role_arn" { value = aws_iam_role.ecs_task.arn }
output "security_group_id" { value = aws_security_group.ecs_tasks.id }
output "log_group_name" { value = aws_cloudwatch_log_group.ecs.name }

// Updated: 2024-07-30

// Updated: 2024-09-02

// Updated: 2024-09-24

// Updated: 2025-03-03

// Updated: 2025-06-13

// Updated: 2025-09-25

// Updated: 2025-11-19

// Updated: 2026-01-02

// Updated: 2026-01-22

// Updated: 2026-02-02
