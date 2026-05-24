# =============================================================================
# modules/ecs/outputs.tf — Desafio 3 · Carvajal Digital
# =============================================================================

output "cluster_name" {
  description = "Nombre del cluster ECS"
  value       = aws_ecs_cluster.this.name
}

output "cluster_arn" {
  description = "ARN del cluster ECS"
  value       = aws_ecs_cluster.this.arn
}

output "service_name" {
  description = "Nombre del servicio ECS"
  value       = aws_ecs_service.this.name
}

output "task_definition_arn" {
  description = "ARN de la task definition activa"
  value       = aws_ecs_task_definition.this.arn
}

output "ecs_security_group_id" {
  description = "ID del Security Group del servicio ECS"
  value       = aws_security_group.ecs.id
}

output "cloudwatch_log_group" {
  description = "Nombre del log group en CloudWatch"
  value       = aws_cloudwatch_log_group.this.name
}

output "execution_role_arn" {
  description = "ARN del IAM Role de ejecucion de ECS"
  value       = aws_iam_role.execution.arn
}
