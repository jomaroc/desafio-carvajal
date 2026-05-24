# =============================================================================
# terraform.tfvars (raiz) — Desafio 3 · Carvajal Digital
# =============================================================================

aws_region   = "us-east-1"
project_name = "carvajal-devops"
environment  = "dev"

# Remote state del Desafio 2
tfstate_bucket = "carvajal-challenge-bucket"
tfstate_key    = "desafio2/terraform.tfstate"

# Imagen Docker (Desafio 1)
docker_image = "jomaroc/devboard-carvajal:latest"

# Configuracion de la app
app_port      = 80
desired_count = 2

# Recursos Fargate por contenedor
task_cpu    = 256
task_memory = 512

tags = {
  Owner      = "DevOps Team"
  CostCenter = "Challenge-2025"
}
