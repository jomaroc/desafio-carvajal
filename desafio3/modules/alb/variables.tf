# =============================================================================
# modules/alb/variables.tf — Desafio 3 · Carvajal Digital
# =============================================================================

variable "project_name" {
  description = "Prefijo para nombrar los recursos del ALB"
  type        = string
}

variable "environment" {
  description = "Entorno: dev | staging | prod (activa deletion_protection en prod)"
  type        = string
}

variable "vpc_id" {
  description = "ID de la VPC donde se creara el ALB"
  type        = string
}

variable "public_subnet_ids" {
  description = "Lista de IDs de subnets publicas donde vivira el ALB (minimo 2)"
  type        = list(string)

  validation {
    condition     = length(var.public_subnet_ids) >= 2
    error_message = "El ALB necesita al menos 2 subnets publicas en diferentes AZs."
  }
}

variable "app_port" {
  description = "Puerto de la aplicacion al que el ALB envia el trafico"
  type        = number
  default     = 80
}

variable "tags" {
  description = "Tags que se aplicaran a todos los recursos del modulo"
  type        = map(string)
  default     = {}
}
