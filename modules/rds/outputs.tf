output "db_instance_id" { value = aws_db_instance.main.id }
output "db_instance_endpoint" { value = aws_db_instance.main.endpoint }
output "db_instance_address" { value = aws_db_instance.main.address }
output "db_instance_port" { value = aws_db_instance.main.port }
output "db_name" { value = aws_db_instance.main.db_name }
output "security_group_id" { value = aws_security_group.rds.id }
output "secret_arn" { value = aws_secretsmanager_secret.db_password.arn }

// Updated: 2024-06-05

// Updated: 2024-06-05

// Updated: 2024-06-19

// Updated: 2024-07-22

// Updated: 2024-09-19

// Updated: 2024-11-15

// Updated: 2025-04-10

// Updated: 2025-07-02

// Updated: 2025-08-20

// Updated: 2026-02-25

// Updated: 2026-02-25
