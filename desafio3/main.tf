# =============================================================================
# main.tf (raiz) — Desafio 3 · Carvajal Digital
#
# Orquesta los dos modulos reutilizables:
#   - modules/alb  → Application Load Balancer + Security Group + Target Group
#   - modules/ecs  → Cluster + Task Definition + Service + IAM + CloudWatch
#
# La red (VPC/subnets) se lee del estado remoto del Desafio 2.
# =============================================================================

terraform {
  required_version = ">= 1.3.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

provider "aws" {
  region = var.aws_region
}

# =============================================================================
# ESTADO REMOTO — lee outputs del Desafio 2 desde S3
# =============================================================================
data "terraform_remote_state" "vpc" {
  backend = "s3"

  config = {
    bucket = var.tfstate_bucket
    key    = var.tfstate_key
    region = var.aws_region
  }
}

locals {
  vpc_id             = data.terraform_remote_state.vpc.outputs.vpc_id
  public_subnet_ids  = data.terraform_remote_state.vpc.outputs.public_subnet_ids
  private_subnet_ids = data.terraform_remote_state.vpc.outputs.private_subnet_ids

  common_tags = merge(var.tags, {
    Project     = var.project_name
    Environment = var.environment
    ManagedBy   = "Terraform"
  })
}

# =============================================================================
# MODULO: ALB
#
# Crea el Application Load Balancer en las subnets publicas.
# Expone como output el ARN del target group para que ECS pueda registrarse.
# =============================================================================
module "alb" {
  source = "./modules/alb"

  project_name      = var.project_name
  environment       = var.environment
  vpc_id            = local.vpc_id
  public_subnet_ids = local.public_subnet_ids
  app_port          = var.app_port
  tags              = local.common_tags
}

# =============================================================================
# MODULO: ECS
#
# Crea el cluster Fargate, la task definition y el service.
# Recibe el ARN del target group del modulo ALB para registrar los contenedores.
# =============================================================================
module "ecs" {
  source = "./modules/ecs"

  project_name        = var.project_name
  environment         = var.environment
  aws_region          = var.aws_region
  vpc_id              = local.vpc_id
  private_subnet_ids  = local.private_subnet_ids
  alb_security_group_id = module.alb.alb_security_group_id
  target_group_arn    = module.alb.target_group_arn
  docker_image        = var.docker_image
  app_port            = var.app_port
  desired_count       = var.desired_count
  task_cpu            = var.task_cpu
  task_memory         = var.task_memory
  tags                = local.common_tags

  # ECS depende de que el listener del ALB exista antes de arrancar
  depends_on = [module.alb]
}
