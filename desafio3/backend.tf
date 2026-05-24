# =============================================================================
# backend.tf (raiz) — Desafio 3 · Carvajal Digital
# =============================================================================

terraform {
  backend "s3" {
    bucket  = "carvajal-challenge-bucket"
    key     = "desafio3/terraform.tfstate"
    region  = "us-east-1"
    encrypt = true
  }
}
