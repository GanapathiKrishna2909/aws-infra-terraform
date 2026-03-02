output "vpc_id" {
  description = "ID of the VPC"
  value       = aws_vpc.main.id
}

output "vpc_cidr" {
  description = "CIDR block of the VPC"
  value       = aws_vpc.main.cidr_block
}

output "public_subnet_ids" {
  description = "IDs of public subnets"
  value       = aws_subnet.public[*].id
}

output "private_subnet_ids" {
  description = "IDs of private subnets"
  value       = aws_subnet.private[*].id
}

output "data_subnet_ids" {
  description = "IDs of data subnets"
  value       = aws_subnet.data[*].id
}

output "nat_gateway_ids" {
  description = "IDs of NAT gateways"
  value       = aws_nat_gateway.main[*].id
}

output "internet_gateway_id" {
  description = "ID of the Internet Gateway"
  value       = aws_internet_gateway.main.id
}

// Updated: 2024-06-10

// Updated: 2024-06-11

// Updated: 2024-07-31

// Updated: 2024-09-16

// Updated: 2025-01-25

// Updated: 2025-02-05

// Updated: 2025-04-23

// Updated: 2025-05-15

// Updated: 2025-06-02

// Updated: 2025-06-12

// Updated: 2025-06-14

// Updated: 2026-02-25

// Updated: 2026-02-27

// Updated: 2026-03-02
