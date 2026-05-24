# =============================================================================
# outputs.tf — Desafío 2 · Carvajal Digital
# Exporta los valores clave de la VPC para que el Desafío 3 pueda
# consumirlos vía terraform_remote_state
# =============================================================================

output "vpc_id" {
  description = "ID de la VPC creada"
  value       = aws_vpc.main.id
}

output "vpc_cidr" {
  description = "Bloque CIDR de la VPC"
  value       = aws_vpc.main.cidr_block
}

output "public_subnet_ids" {
  description = "IDs de las 3 subnets públicas"
  value       = aws_subnet.public[*].id
}

output "private_subnet_ids" {
  description = "IDs de las 3 subnets privadas"
  value       = aws_subnet.private[*].id
}

output "internet_gateway_id" {
  description = "ID del Internet Gateway"
  value       = aws_internet_gateway.main.id
}

output "nat_gateway_id" {
  description = "ID del NAT Gateway"
  value       = aws_nat_gateway.main.id
}

output "nat_gateway_public_ip" {
  description = "IP pública del NAT Gateway (Elastic IP)"
  value       = aws_eip.nat.public_ip
}

output "public_route_table_id" {
  description = "ID del Route Table público"
  value       = aws_route_table.public.id
}

output "private_route_table_id" {
  description = "ID del Route Table privado"
  value       = aws_route_table.private.id
}

output "availability_zones" {
  description = "AZs utilizadas para las subnets"
  value       = local.azs
}
