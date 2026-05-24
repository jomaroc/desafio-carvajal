# =============================================================================
# outputs.tf (raiz) — Desafio 3 · Carvajal Digital
#
# Expone los outputs de ambos modulos hacia el usuario.
# =============================================================================

output "app_url" {
  description = "URL publica para acceder a la aplicacion (DNS del ALB)"
  value       = module.alb.alb_url
}

output "alb_dns_name" {
  description = "DNS name del Application Load Balancer"
  value       = module.alb.alb_dns_name
}

output "alb_arn" {
  description = "ARN del Application Load Balancer"
  value       = module.alb.alb_arn
}

output "ecs_cluster_name" {
  description = "Nombre del cluster ECS"
  value       = module.ecs.cluster_name
}

output "ecs_service_name" {
  description = "Nombre del servicio ECS"
  value       = module.ecs.service_name
}

output "cloudwatch_log_group" {
  description = "Log group de CloudWatch para ver logs de los contenedores"
  value       = module.ecs.cloudwatch_log_group
}
