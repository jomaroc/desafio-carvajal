# =============================================================================
# terraform.tfvars
# =============================================================================

# ── AWS ────────────────────────────────────────────────────────────────────
aws_region = "us-east-1"

# ── Proyecto ───────────────────────────────────────────────────────────────
project_name = "carvajal-devops"
environment  = "dev"

# ── Red ────────────────────────────────────────────────────────────────────

vpc_cidr = "10.0.0.0/16"

# Subnets PÚBLICAS — una por Availability Zone
public_subnet_cidrs = [
  "10.0.1.0/24",
  "10.0.2.0/24",
  "10.0.3.0/24",
]

# Subnets PRIVADAS — una por Availability Zone
private_subnet_cidrs = [
  "10.0.11.0/24",
  "10.0.12.0/24",
  "10.0.13.0/24",
]

# ── Tags adicionales (opcionales) ──────────────────────────────────────────
tags = {
  Owner = "DevOps Team"
}
