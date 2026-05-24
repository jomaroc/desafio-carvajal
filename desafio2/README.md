# Infraestructura VPC — Desafío 2 · Carvajal Digital

Terraform que crea una VPC en AWS con 3 subnets públicas, 3 subnets privadas,
Internet Gateway, NAT Gateway y route tables correctamente configurados.

---

## Arquitectura creada

```
VPC (10.0.0.0/16)
│
├── Internet Gateway (1 solo, asociado a la VPC)
│
├── Subnets PÚBLICAS (con ruta → IGW)
│   ├── public-subnet-1  10.0.1.0/24   AZ-1
│   ├── public-subnet-2  10.0.2.0/24   AZ-2
│   └── public-subnet-3  10.0.3.0/24   AZ-3
│         │
│         └── NAT Gateway + Elastic IP (en public-subnet-1)
│
└── Subnets PRIVADAS (con ruta → NAT Gateway)
    ├── private-subnet-1  10.0.11.0/24  AZ-1
    ├── private-subnet-2  10.0.12.0/24  AZ-2
    └── private-subnet-3  10.0.13.0/24  AZ-3
```

---

## Estructura de archivos

```
desafio2/
├── main.tf           ← VPC, subnets, IGW, NAT, route tables
├── variables.tf      ← Declaración de variables
├── outputs.tf        ← Valores exportados (IDs de subnets, VPC, etc.)
├── terraform.tfvars  ← Valores de configuración
└── README.md         ← Este archivo
```

---

## Prerequisitos

- [Terraform >= 1.3](https://developer.hashicorp.com/terraform/install)
- Cuenta de AWS con permisos para crear VPC, subnets, IGW, NAT Gateway, EIP
- Credenciales de AWS configuradas

---

## Configurar credenciales de AWS

**Opción A — Variables de entorno (recomendado para CI/CD)**
```bash
export AWS_ACCESS_KEY_ID="AKIA..."
export AWS_SECRET_ACCESS_KEY="tu-secret"
export AWS_DEFAULT_REGION="us-east-1"
```

**Opción B — AWS CLI**
```bash
aws configure
```

---

## Despliegue

### Paso 0 — Crear el bucket S3 para el estado remoto

Este paso es obligatorio antes de `terraform init`, porque el `backend.tf`
apunta a ese bucket. El mismo bucket lo usará también el Desafío 3.

```bash
BUCKET_NAME="nombre-bucket"   
REGION="us-east-1"

# Crear el bucket
aws s3 mb s3://${BUCKET_NAME} --region ${REGION}

# Habilitar versionamiento (permite recuperar estados anteriores)
aws s3api put-bucket-versioning \
  --bucket ${BUCKET_NAME} \
  --versioning-configuration Status=Enabled

# Bloquear acceso público
aws s3api put-public-access-block \
  --bucket ${BUCKET_NAME} \
  --public-access-block-configuration \
  "BlockPublicAcls=true,IgnorePublicAcls=true,BlockPublicPolicy=true,RestrictPublicBuckets=true"
```

Luego se debe editar `backend.tf` y reemplazar el nombre del bucket:
```hcl
bucket = "nombre-bucket"
```

### Paso 1 — Inicializar Terraform

```bash
# Descarga el provider de AWS y conecta al backend S3
terraform init
```

### Paso 2 — Revisar el plan

```bash
terraform plan -var-file="terraform.tfvars"
```

### Paso 3 — Aplicar la infraestructura

```bash
terraform apply -var-file="terraform.tfvars"
# Escribe "yes" cuando lo pida para confirmar
```

Al terminar, el estado queda guardado en:
`s3://nombre-bucket/desafio2/terraform.tfstate`

El Desafío 3 leerá ese archivo para obtener los IDs de la VPC y subnets.

### Destruir la infraestructura

```bash
terraform destroy -var-file="terraform.tfvars"
```

---

## Outputs generados

Después del `apply`, Terraform muestra:

| Output | Descripción |
|--------|-------------|
| `vpc_id` | ID de la VPC |
| `public_subnet_ids` | Lista de IDs de subnets públicas |
| `private_subnet_ids` | Lista de IDs de subnets privadas |
| `internet_gateway_id` | ID del Internet Gateway |
| `nat_gateway_id` | ID del NAT Gateway |
| `nat_gateway_public_ip` | IP pública del NAT (Elastic IP) |

Estos valores son consumidos por el Desafío 3 via `terraform_remote_state`.


---

*Carvajal Digital · DevOps Challenge*
