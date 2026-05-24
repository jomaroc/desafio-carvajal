# =============================================================================
# modules/ecs/main.tf — Desafio 3 · Carvajal Digital
#
# Modulo reutilizable para ECS Fargate.
#
# Crea:
#   - Security Group del servicio ECS  (solo acepta trafico del SG del ALB)
#   - IAM Role de ejecucion           (permisos para pull de imagen y logs)
#   - CloudWatch Log Group            (almacena logs de los contenedores)
#   - ECS Cluster                     (espacio logico para las tasks)
#   - ECS Task Definition             (que imagen correr y con que config)
#   - ECS Service                     (mantiene N replicas corriendo)
#
# Este modulo NO sabe nada del ALB internamente.
# Recibe el SG del ALB y el ARN del target group como variables.
# =============================================================================

# ── Security Group del servicio ECS ───────────────────────────────────────
# Solo acepta trafico proveniente del Security Group del ALB.
# Nadie de internet puede llegar directamente a los contenedores.
resource "aws_security_group" "ecs" {
  name        = "${var.project_name}-ecs-sg"
  description = "ECS Security Group - allows traffic only from ALB Security Group"
  vpc_id      = var.vpc_id

  # Ingress: SOLO desde el SG del ALB en el puerto de la app
  ingress {
    description     = "Traffic from ALB Security Group only"
    from_port       = var.app_port
    to_port         = var.app_port
    protocol        = "tcp"
    security_groups = [var.alb_security_group_id]
  }

  # Egress: los contenedores pueden salir a internet via NAT Gateway
  # (para llamar a JokeAPI y RandomFox)
  egress {
    description = "Allow all outbound via NAT Gateway"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = merge(var.tags, {
    Name = "${var.project_name}-ecs-sg"
  })
}

# ── IAM Role de ejecucion ─────────────────────────────────────────────────
# Fargate necesita este rol para:
#   - Descargar la imagen desde Docker Hub
#   - Enviar logs a CloudWatch
resource "aws_iam_role" "execution" {
  name = "${var.project_name}-ecs-execution-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Action    = "sts:AssumeRole"
      Effect    = "Allow"
      Principal = { Service = "ecs-tasks.amazonaws.com" }
    }]
  })

  tags = var.tags
}

resource "aws_iam_role_policy_attachment" "execution" {
  role       = aws_iam_role.execution.name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AmazonECSTaskExecutionRolePolicy"
}

# ── CloudWatch Log Group ───────────────────────────────────────────────────
# Los logs de los contenedores se guardan aqui.
# Se eliminan automaticamente despues de retention_days dias.
resource "aws_cloudwatch_log_group" "this" {
  name              = "/ecs/${var.project_name}"
  retention_in_days = var.log_retention_days

  tags = var.tags
}

# ── ECS Cluster ───────────────────────────────────────────────────────────
# Espacio logico donde corren las tasks de Fargate.
# Container Insights habilita metricas detalladas en CloudWatch.
resource "aws_ecs_cluster" "this" {
  name = "${var.project_name}-cluster"

  setting {
    name  = "containerInsights"
    value = "enabled"
  }

  tags = merge(var.tags, {
    Name = "${var.project_name}-cluster"
  })
}

# ── ECS Task Definition ───────────────────────────────────────────────────
# Define QUE contenedor correr, con cuantos recursos y como configurarlo.
# Es el "template" que ECS usa cada vez que lanza una replica.
resource "aws_ecs_task_definition" "this" {
  family                   = "${var.project_name}-task"
  network_mode             = "awsvpc"       # Obligatorio para Fargate
  requires_compatibilities = ["FARGATE"]
  cpu                      = var.task_cpu
  memory                   = var.task_memory
  execution_role_arn       = aws_iam_role.execution.arn

  container_definitions = jsonencode([{
    name  = var.project_name
    image = var.docker_image

    portMappings = [{
      containerPort = var.app_port
      protocol      = "tcp"
    }]

    # Los logs van a CloudWatch automaticamente
    logConfiguration = {
      logDriver = "awslogs"
      options = {
        "awslogs-group"         = aws_cloudwatch_log_group.this.name
        "awslogs-region"        = var.aws_region
        "awslogs-stream-prefix" = "ecs"
      }
    }

    # Health check interno del contenedor
    healthCheck = {
      command     = ["CMD-SHELL", "wget -q -O- http://localhost:${var.app_port}/ || exit 1"]
      interval    = 30
      timeout     = 5
      retries     = 3
      startPeriod = 10
    }

    environment = []
    essential   = true
  }])

  tags = merge(var.tags, {
    Name = "${var.project_name}-task"
  })
}

# ── ECS Service ───────────────────────────────────────────────────────────
# Garantiza que siempre haya N replicas activas.
# Si un contenedor muere, ECS lanza uno nuevo automaticamente.
# Las tasks se distribuyen entre las subnets privadas para alta disponibilidad.
resource "aws_ecs_service" "this" {
  name            = "${var.project_name}-service"
  cluster         = aws_ecs_cluster.this.id
  task_definition = aws_ecs_task_definition.this.arn
  desired_count   = var.desired_count
  launch_type     = "FARGATE"

  # Rolling update sin downtime:
  # Nunca baja de 50% de tasks disponibles durante un deploy
  deployment_minimum_healthy_percent = 50
  deployment_maximum_percent         = 200

  # Los contenedores corren en subnets PRIVADAS sin IP publica
  network_configuration {
    subnets          = var.private_subnet_ids
    security_groups  = [aws_security_group.ecs.id]
    assign_public_ip = false
  }

  # Registra automaticamente los contenedores en el Target Group del ALB
  load_balancer {
    target_group_arn = var.target_group_arn
    container_name   = var.project_name
    container_port   = var.app_port
  }

  depends_on = [aws_iam_role_policy_attachment.execution]

  tags = merge(var.tags, {
    Name = "${var.project_name}-service"
  })
}
