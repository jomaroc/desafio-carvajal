# =============================================================================
# main.tf — Desafío 2 · Carvajal Digital
#
# Crea una VPC en AWS con:
#   - 3 subnets públicas  (una por Availability Zone)
#   - 3 subnets privadas  (una por Availability Zone)
#   - 1 Internet Gateway  (permite salida a internet desde subnets públicas)
#   - 1 NAT Gateway       (permite que subnets privadas salgan a internet)
#   - Route tables correctamente asociadas
# =============================================================================

# ── Provider de AWS ────────────────────────────────────────────────────────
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

# ── Data source: Availability Zones disponibles ────────────────────────────
# Terraform consulta automáticamente cuáles AZs existen en la región elegida.
# Así no hay que quemarlas como  "us-east-1a", "us-east-1b", etc.
data "aws_availability_zones" "available" {
  state = "available"
}

# ── Locals ─────────────────────────────────────────────────────────────────
# Variables calculadas internamente (no las configura el usuario).
locals {
  # Tomamos las primeras 3 AZs disponibles en la región
  azs = slice(data.aws_availability_zones.available.names, 0, 3)

  # Tags comunes que se aplicarán a todos los recursos
  common_tags = merge(var.tags, {
    Project     = var.project_name
    Environment = var.environment
    ManagedBy   = "Terraform"
  })
}

# =============================================================================
# VPC
# =============================================================================

resource "aws_vpc" "main" {
  cidr_block           = var.vpc_cidr
  enable_dns_hostnames = true
  enable_dns_support   = true

  tags = merge(local.common_tags, {
    Name = "${var.project_name}-vpc"
  })
}

# =============================================================================
# INTERNET GATEWAY
# =============================================================================

resource "aws_internet_gateway" "main" {
  vpc_id = aws_vpc.main.id

  tags = merge(local.common_tags, {
    Name = "${var.project_name}-igw"
  })
}

# =============================================================================
# SUBNETS PÚBLICAS  (3 — una por AZ)
# =============================================================================

resource "aws_subnet" "public" {
  count = 3

  vpc_id                  = aws_vpc.main.id
  cidr_block              = var.public_subnet_cidrs[count.index]
  availability_zone       = local.azs[count.index]
  map_public_ip_on_launch = true

  tags = merge(local.common_tags, {
    Name                     = "${var.project_name}-public-subnet-${count.index + 1}"
    Tier                     = "Public"
    "kubernetes.io/role/elb" = "1"
  })
}

# =============================================================================
# SUBNETS PRIVADAS  (3 — una por AZ)
# =============================================================================

resource "aws_subnet" "private" {
  count = 3

  vpc_id                  = aws_vpc.main.id
  cidr_block              = var.private_subnet_cidrs[count.index]
  availability_zone       = local.azs[count.index]
  map_public_ip_on_launch = false

  tags = merge(local.common_tags, {
    Name                              = "${var.project_name}-private-subnet-${count.index + 1}"
    Tier                              = "Private"
    "kubernetes.io/role/internal-elb" = "1"
  })
}

# =============================================================================
# NAT GATEWAY
#
# Permite que los recursos en subnets PRIVADAS salgan a internet
# =============================================================================

resource "aws_eip" "nat" {
  domain = "vpc"

  tags = merge(local.common_tags, {
    Name = "${var.project_name}-nat-eip"
  })

  depends_on = [aws_internet_gateway.main]
}

resource "aws_nat_gateway" "main" {
  allocation_id = aws_eip.nat.id
  subnet_id     = aws_subnet.public[0].id # El NAT vive en la primera subnet pública

  tags = merge(local.common_tags, {
    Name = "${var.project_name}-nat-gw"
  })

  depends_on = [aws_internet_gateway.main]
}

# =============================================================================
# ROUTE TABLE — PÚBLICA
# =============================================================================

resource "aws_route_table" "public" {
  vpc_id = aws_vpc.main.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.main.id
  }

  tags = merge(local.common_tags, {
    Name = "${var.project_name}-public-rt"
  })
}

# Asocia el route table público a cada subnet pública
resource "aws_route_table_association" "public" {
  count = 3

  subnet_id      = aws_subnet.public[count.index].id
  route_table_id = aws_route_table.public.id
}

# =============================================================================
# ROUTE TABLE — PRIVADA
# =============================================================================

resource "aws_route_table" "private" {
  vpc_id = aws_vpc.main.id

  route {
    cidr_block     = "0.0.0.0/0"
    nat_gateway_id = aws_nat_gateway.main.id
  }

  tags = merge(local.common_tags, {
    Name = "${var.project_name}-private-rt"
  })
}

# Asocia el route table privado a cada subnet privada
resource "aws_route_table_association" "private" {
  count = 3

  subnet_id      = aws_subnet.private[count.index].id
  route_table_id = aws_route_table.private.id
}

