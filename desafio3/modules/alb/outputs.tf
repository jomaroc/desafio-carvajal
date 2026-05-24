# =============================================================================
# modules/alb/outputs.tf — Desafio 3 · Carvajal Digital
#
# Exporta los valores que el modulo ECS necesita para conectarse al ALB.
# =============================================================================

output "alb_arn" {
  description = "ARN del Application Load Balancer"
  value       = aws_lb.this.arn
}

output "alb_dns_name" {
  description = "DNS name del ALB para acceder a la aplicacion"
  value       = aws_lb.this.dns_name
}

output "alb_url" {
  description = "URL completa del ALB"
  value       = "http://${aws_lb.this.dns_name}"
}

output "alb_security_group_id" {
  description = "ID del Security Group del ALB — ECS lo necesita para su regla de ingress"
  value       = aws_security_group.alb.id
}

output "target_group_arn" {
  description = "ARN del Target Group — ECS registra sus tasks aqui"
  value       = aws_lb_target_group.this.arn
}

output "listener_arn" {
  description = "ARN del Listener HTTP del ALB"
  value       = aws_lb_listener.http.arn
}
