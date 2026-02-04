output "redis_endpoint" { value = aws_elasticache_replication_group.main.primary_endpoint_address }
output "redis_reader_endpoint" { value = aws_elasticache_replication_group.main.reader_endpoint_address }
output "redis_port" { value = aws_elasticache_replication_group.main.port }
output "security_group_id" { value = aws_security_group.redis.id }
output "replication_group_id" { value = aws_elasticache_replication_group.main.id }

// Updated: 2024-05-21

// Updated: 2024-06-19

// Updated: 2024-11-29

// Updated: 2024-12-27

// Updated: 2025-01-23

// Updated: 2025-05-02

// Updated: 2025-05-14

// Updated: 2025-05-29

// Updated: 2025-06-12

// Updated: 2025-07-03

// Updated: 2026-01-15

// Updated: 2026-02-04
