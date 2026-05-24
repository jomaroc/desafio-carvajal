# Alta Disponibilidad con modulos Terraform — Desafio 3 · Carvajal Digital

Despliega la app del Desafio 1 en alta disponibilidad usando dos modulos
Terraform reutilizables: uno para el ALB y otro para ECS Fargate.

---

## Estructura del proyecto

```
desafio3/
├── main.tf                  <- Orquesta los dos modulos
├── variables.tf             <- Variables de la raiz
├── outputs.tf               <- Expone outputs de ambos modulos
├── backend.tf               <- Estado remoto en S3
├── terraform.tfvars         <- Valores de configuracion
│
└── modules/
    ├── alb/                 <- Modulo reutilizable: Application Load Balancer
    │   ├── main.tf          <- SG del ALB + ALB + Target Group + Listener
    │   ├── variables.tf     <- Inputs del modulo
    │   └── outputs.tf       <- ARNs e IDs que ECS necesita
    │
    └── ecs/                 <- Modulo reutilizable: ECS Fargate
        ├── main.tf          <- SG ECS + IAM + CloudWatch + Cluster + Task + Service
        ├── variables.tf     <- Inputs del modulo
        └── outputs.tf       <- Nombre del cluster, servicio y log group
```

---

## Como se conectan los modulos

```
main.tf (raiz)
    │
    ├── module "alb"
    │       Inputs:  vpc_id, public_subnet_ids, app_port
    │       Outputs: alb_security_group_id  ──┐
    │                target_group_arn       ──┤
    │                alb_url                  │
    │                                         │
    └── module "ecs"                          │
            Inputs:  vpc_id                   │
                     private_subnet_ids       │
                     alb_security_group_id ◄──┘  (sale del modulo ALB)
                     target_group_arn     ◄──┘   (sale del modulo ALB)
                     docker_image
                     desired_count
```

El modulo ECS no sabe nada del ALB internamente.
El modulo ALB no sabe nada de ECS internamente.
La conexion ocurre solo en `main.tf` de la raiz.

---

## Que crea cada modulo

### Modulo ALB (`modules/alb`)

| Recurso | Descripcion |
|---------|-------------|
| `aws_security_group.alb` | Permite HTTP :80 desde 0.0.0.0/0 |
| `aws_lb.this` | ALB en subnets publicas |
| `aws_lb_target_group.this` | Target group con health check en `/` |
| `aws_lb_listener.http` | Listener HTTP :80 → forward al TG |

### Modulo ECS (`modules/ecs`)

| Recurso | Descripcion |
|---------|-------------|
| `aws_security_group.ecs` | Solo acepta trafico del SG del ALB |
| `aws_iam_role.execution` | Permisos para pull de imagen y logs |
| `aws_cloudwatch_log_group.this` | `/ecs/carvajal-devops` — 30 dias |
| `aws_ecs_cluster.this` | Cluster con Container Insights activo |
| `aws_ecs_task_definition.this` | Template del contenedor con health check |
| `aws_ecs_service.this` | Mantiene N tasks en subnets privadas |

---

## Prerequisitos

1. Desafio 2 desplegado con backend S3 configurado
2. Imagen Docker del Desafio 1 en Docker Hub (multi-arch: amd64 + arm64)
3. Terraform >= 1.3 y AWS CLI configurados

---

## Despliegue paso a paso

### Paso 1 — Configurar variables

Edita `terraform.tfvars`:

```hcl
tfstate_bucket = "nombre-bucket"
docker_image   = "tuusuario/devboard-carvajal:latest"
```
Deben indicarse el nombre de bucket usado en el desafio2 y el usuario utilizado en DockerHub para registrar la imagen

Edita `backend.tf`:
```hcl
bucket = "nombre-bucket"
```

### Paso 2 — Inicializar y desplegar

```bash
terraform init
terraform plan  -var-file="terraform.tfvars"
terraform apply -var-file="terraform.tfvars"
```

### Paso 3 — Acceder a la aplicacion

Al terminar el apply, Terraform muestra:

```
Outputs:

app_url              = "http://carvajal-devops-alb-xxxx.us-east-1.elb.amazonaws.com"
ecs_cluster_name     = "carvajal-devops-cluster"
cloudwatch_log_group = "/ecs/carvajal-devops"
```

Abre `app_url` en el navegador. Espera ~1 minuto para que los health checks pasen.

---

## Reutilizar los modulos en otros proyectos

Los modulos aceptan cualquier combinacion de VPC/subnets y cualquier imagen Docker:

```hcl
# Ejemplo: desplegar una segunda app en el mismo entorno
module "alb_v2" {
  source = "./modules/alb"

  project_name      = "otro-proyecto"
  environment       = "prod"
  vpc_id            = "vpc-xxxxxxxxx"
  public_subnet_ids = ["subnet-aaa", "subnet-bbb", "subnet-ccc"]
  app_port          = 3000
}

module "ecs_v2" {
  source = "./modules/ecs"

  project_name          = "otro-proyecto"
  environment           = "prod"
  aws_region            = "us-east-1"
  vpc_id                = "vpc-xxxxxxxxx"
  private_subnet_ids    = ["subnet-xxx", "subnet-yyy", "subnet-zzz"]
  alb_security_group_id = module.alb_v2.alb_security_group_id
  target_group_arn      = module.alb_v2.target_group_arn
  docker_image          = "miusuario/otra-app:latest"
  desired_count         = 3
  task_cpu              = 512
  task_memory           = 1024
}
```

---

## Comandos utiles

```bash
# Ver logs en tiempo real
aws logs tail /ecs/carvajal-devops --follow --region us-east-1

# Escalar el numero de contenedores (edita tfvars y aplica)
# desired_count = 4
terraform apply -var-file="terraform.tfvars"

# Forzar un nuevo deploy (actualizar imagen)
aws ecs update-service \
  --cluster carvajal-devops-cluster \
  --service carvajal-devops-service \
  --force-new-deployment \
  --region us-east-1

# Destruir todo
terraform destroy -var-file="terraform.tfvars"
```

---

*Carvajal Digital · DevOps Challenge*
