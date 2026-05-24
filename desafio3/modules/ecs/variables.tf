# =============================================================================
# modules/ecs/variables.tf — Desafio 3 · Carvajal Digital
# =============================================================================

variable "project_name" {
  description = "Prefijo para nombrar los recursos del modulo ECS"
  type        = string
}

variable "environment" {
  description = "Entorno: dev | staging | prod"
  type        = string
}

variable "aws_region" {
  description = "Region de AWS (necesaria para configurar los logs de CloudWatch)"
  type        = string
}

variable "vpc_id" {
  description = "ID de la VPC donde se creara el Security Group de ECS"
  type        = string
}

variable "private_subnet_ids" {
  description = "Lista de IDs de subnets privadas donde correran los contenedores"
  type        = list(string)

  validation {
    condition     = length(var.private_subnet_ids) >= 2
    error_message = "Se necesitan al menos 2 subnets privadas para alta disponibilidad."
  }
}

variable "alb_security_group_id" {
  description = "ID del Security Group del ALB — solo el trafico de este SG entra a los contenedores"
  type        = string
}

variable "target_group_arn" {
  description = "ARN del Target Group del ALB donde se registraran los contenedores"
  type        = string
}

variable "docker_image" {
  description = "Imagen Docker a ejecutar. Formato: usuario/repo:tag"
  type        = string
}

variable "app_port" {
  description = "Puerto en el que escucha la aplicacion dentro del contenedor"
  type        = number
  default     = 80
}

variable "desired_count" {
  description = "Numero de replicas (tasks) que deben estar corriendo simultaneamente"
  type        = number
  default     = 2
}

variable "task_cpu" {
  description = "CPU asignada a cada task (256 = 0.25 vCPU)"
  type        = number
  default     = 256
}

variable "task_memory" {
  description = "Memoria RAM asignada a cada task (en MB)"
  type        = number
  default     = 512
}

variable "log_retention_days" {
  description = "Dias que se conservan los logs en CloudWatch antes de eliminarse"
  type        = number
  default     = 30

  validation {
    condition     = contains([1, 3, 5, 7, 14, 30, 60, 90, 120, 150, 180, 365], var.log_retention_days)
    error_message = "Los dias validos de retencion son: 1, 3, 5, 7, 14, 30, 60, 90, 120, 150, 180, 365."
  }
}

variable "tags" {
  description = "Tags que se aplicaran a todos los recursos del modulo"
  type        = map(string)
  default     = {}
}
