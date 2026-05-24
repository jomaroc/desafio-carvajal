# =============================================================================
# variables.tf (raiz) — Desafio 3 · Carvajal Digital
# =============================================================================

variable "aws_region" {
  description = "Region de AWS donde se desplegara la infraestructura"
  type        = string
  default     = "us-east-1"
}

variable "project_name" {
  description = "Nombre del proyecto. Se usa como prefijo en todos los recursos"
  type        = string
  default     = "carvajal-devops"
}

variable "environment" {
  description = "Entorno de despliegue: dev | staging | prod"
  type        = string
  default     = "dev"

  validation {
    condition     = contains(["dev", "staging", "prod"], var.environment)
    error_message = "El entorno debe ser dev, staging o prod."
  }
}

# ── Remote state del Desafio 2 ─────────────────────────────────────────────
variable "tfstate_bucket" {
  description = "Nombre del bucket S3 donde esta el estado del Desafio 2"
  type        = string
}

variable "tfstate_key" {
  description = "Ruta del tfstate del Desafio 2 dentro del bucket S3"
  type        = string
  default     = "desafio2/terraform.tfstate"
}

# ── Contenedor ─────────────────────────────────────────────────────────────
variable "docker_image" {
  description = "Imagen Docker del Desafio 1. Formato: usuario/repo:tag"
  type        = string
}

variable "app_port" {
  description = "Puerto en el que escucha la aplicacion dentro del contenedor"
  type        = number
  default     = 80
}

variable "desired_count" {
  description = "Numero de replicas (tasks de ECS) corriendo simultaneamente"
  type        = number
  default     = 2

  validation {
    condition     = var.desired_count >= 1
    error_message = "Se requiere al menos 1 replica."
  }
}

# ── Recursos del contenedor ────────────────────────────────────────────────
variable "task_cpu" {
  description = "CPU para cada task Fargate (256 = 0.25 vCPU)"
  type        = number
  default     = 256

  validation {
    condition     = contains([256, 512, 1024, 2048, 4096], var.task_cpu)
    error_message = "CPU validos para Fargate: 256, 512, 1024, 2048, 4096."
  }
}

variable "task_memory" {
  description = "Memoria RAM para cada task Fargate (en MB)"
  type        = number
  default     = 512

  validation {
    condition     = contains([512, 1024, 2048, 3072, 4096, 5120, 6144, 7168, 8192], var.task_memory)
    error_message = "Memoria valida en MB: 512, 1024, 2048, 3072, 4096..."
  }
}

variable "tags" {
  description = "Tags adicionales para todos los recursos"
  type        = map(string)
  default     = {}
}
