# =============================================================================
# backend.tf — Desafío 2 · Carvajal Digital
# =============================================================================

terraform {
  backend "s3" {
    bucket  = "carvajal-challenge-bucket"
    key     = "desafio2/terraform.tfstate"
    region  = "us-east-1"
    encrypt = true
  }
}
