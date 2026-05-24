# =============================================================================
# modules/alb/main.tf — Desafio 3 · Carvajal Digital
#
# Modulo reutilizable para Application Load Balancer.
#
# Crea:
#   - Security Group del ALB  (permite :80 desde internet)
#   - Application Load Balancer en subnets publicas
#   - Target Group con health check configurado
#   - Listener HTTP en puerto 80
#
# Este modulo NO sabe nada de ECS. Solo expone el target_group_arn
# para que quien lo llame conecte los contenedores.
# =============================================================================

# ── Security Group del ALB ─────────────────────────────────────────────────
# Unica puerta de entrada publica. Solo permite HTTP (puerto 80).
resource "aws_security_group" "alb" {
  name        = "${var.project_name}-alb-sg"
  description = "ALB Security Group - allows HTTP port 80 from internet"
  vpc_id      = var.vpc_id

  ingress {
    description = "HTTP from internet"
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    description = "Allow all outbound"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = merge(var.tags, {
    Name = "${var.project_name}-alb-sg"
  })
}

# ── Application Load Balancer ──────────────────────────────────────────────
# Vive en las subnets PUBLICAS para recibir trafico de internet.
resource "aws_lb" "this" {
  name               = "${var.project_name}-alb"
  internal           = false
  load_balancer_type = "application"
  security_groups    = [aws_security_group.alb.id]
  subnets            = var.public_subnet_ids

  # En prod se recomienda activar deletion_protection = true
  enable_deletion_protection = var.environment == "prod" ? true : false

  tags = merge(var.tags, {
    Name = "${var.project_name}-alb"
  })
}

# ── Target Group ───────────────────────────────────────────────────────────
# Define como el ALB envia trafico a los contenedores y verifica su salud.
# target_type = "ip" es obligatorio para Fargate (no usa instancias EC2).
resource "aws_lb_target_group" "this" {
  name        = "${var.project_name}-tg"
  port        = var.app_port
  protocol    = "HTTP"
  vpc_id      = var.vpc_id
  target_type = "ip"

  health_check {
    enabled             = true
    path                = "/"
    matcher             = "200"
    interval            = 30
    timeout             = 5
    healthy_threshold   = 2
    unhealthy_threshold = 3
  }

  tags = merge(var.tags, {
    Name = "${var.project_name}-tg"
  })

  # Forzar recreacion del TG si cambia el nombre (evita conflictos)
  lifecycle {
    create_before_destroy = true
  }
}

# ── Listener HTTP ──────────────────────────────────────────────────────────
# Escucha en el puerto 80 y reenvía todo al target group.
resource "aws_lb_listener" "http" {
  load_balancer_arn = aws_lb.this.arn
  port              = 80
  protocol          = "HTTP"

  default_action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.this.arn
  }
}
