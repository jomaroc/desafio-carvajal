# =============================================================================
# variables.tf — Desafío 2 · Carvajal Digital
#
# Declaración de todas las variables del módulo.
# Los valores reales van en terraform.tfvars.
# =============================================================================

variable "aws_region" {
  description = "Región de AWS donde se desplegará la infraestructura"
  type        = string
  default     = "us-east-1"
}

variable "project_name" {
  description = "Nombre del proyecto. Se usa como prefijo para nombrar todos los recursos"
  type        = string
  default     = "carvajal-devops"
}

variable "environment" {
  description = "Entorno de despliegue (dev, staging, prod)"
  type        = string
  default     = "dev"

  validation {
    condition     = contains(["dev", "staging", "prod"], var.environment)
    error_message = "El entorno debe ser uno de: dev, staging, prod."
  }
}

variable "vpc_cidr" {
  description = "Bloque CIDR de la VPC. Debe ser un rango RFC 1918"
  type        = string
  default     = "10.0.0.0/16"

  validation {
    condition     = can(cidrhost(var.vpc_cidr, 0))
    error_message = "El CIDR de la VPC no es válido."
  }
}

variable "public_subnet_cidrs" {
  description = "Lista de 3 CIDRs para las subnets públicas (uno por AZ)"
  type        = list(string)
  default     = ["10.0.1.0/24", "10.0.2.0/24", "10.0.3.0/24"]

  validation {
    condition     = length(var.public_subnet_cidrs) == 3
    error_message = "Se requieren exactamente 3 CIDRs para subnets públicas."
  }
}

variable "private_subnet_cidrs" {
  description = "Lista de 3 CIDRs para las subnets privadas (uno por AZ)"
  type        = list(string)
  default     = ["10.0.11.0/24", "10.0.12.0/24", "10.0.13.0/24"]

  validation {
    condition     = length(var.private_subnet_cidrs) == 3
    error_message = "Se requieren exactamente 3 CIDRs para subnets privadas."
  }
}

variable "tags" {
  description = "Tags adicionales que se agregarán a todos los recursos"
  type        = map(string)
  default     = {}
}
