#!/usr/bin/env bash
# =============================================================================
# build-and-push.sh — Desafío 1 · Carvajal Digital
#
# Construye la imagen Docker con soporte multi-arquitectura (amd64 + arm64)
# usando Docker Buildx, garantizando compatibilidad con AWS Fargate (amd64).
# =============================================================================

set -euo pipefail

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
CYAN='\033[0;36m'
BOLD='\033[1m'
NC='\033[0m'

IMAGE_NAME="devboard-carvajal"
IMAGE_TAG="latest"
DATE_TAG=$(date +%Y%m%d-%H%M%S)
BUILDER_NAME="multiarch-builder"

log_info()    { echo -e "${CYAN}[INFO]${NC}  $*"; }
log_success() { echo -e "${GREEN}[OK]${NC}    $*"; }
log_warn()    { echo -e "${YELLOW}[WARN]${NC}  $*"; }
log_error()   { echo -e "${RED}[ERROR]${NC} $*" >&2; }

echo -e "${BOLD}"
echo "╔══════════════════════════════════════════╗"
echo "║   Carvajal Digital — Docker Build & Push  ║"
echo "╚══════════════════════════════════════════╝"
echo -e "${NC}"

# ── Verificar Docker ───────────────────────────────────────────────────────
log_info "Verificando Docker..."
if ! command -v docker &>/dev/null; then
  log_error "Docker no está instalado. https://docs.docker.com/get-docker/"
  exit 1
fi
if ! docker info &>/dev/null; then
  log_error "El daemon de Docker no está corriendo."
  exit 1
fi
log_success "Docker disponible ($(docker --version))"

# ── Verificar/instalar QEMU para emulación de arquitecturas ───────────────
log_info "Configurando soporte multi-arquitectura (QEMU)..."
docker run --privileged --rm tonistiigi/binfmt --install all &>/dev/null || true
log_success "QEMU configurado."

# ── Configurar Buildx ─────────────────────────────────────────────────────
# Buildx es el plugin de Docker que permite builds multi-arquitectura.
log_info "Configurando Docker Buildx..."

# Eliminar builder anterior si existe
docker buildx rm "${BUILDER_NAME}" &>/dev/null || true

# Crear builder nuevo con soporte multi-plataforma
docker buildx create \
  --name "${BUILDER_NAME}" \
  --driver docker-container \
  --platform linux/amd64,linux/arm64 \
  --use

docker buildx inspect --bootstrap
log_success "Buildx listo."

# ── Credenciales Docker Hub ────────────────────────────────────────────────
if [[ -z "${DOCKER_USER:-}" ]]; then
  echo ""
  read -rp "$(echo -e "${CYAN}Usuario de Docker Hub:${NC} ")" DOCKER_USER
fi
if [[ -z "${DOCKER_PASS:-}" ]]; then
  read -rsp "$(echo -e "${CYAN}Password / Access Token:${NC} ")" DOCKER_PASS
  echo ""
fi

FULL_IMAGE="${DOCKER_USER}/${IMAGE_NAME}"

# ── Login en Docker Hub ────────────────────────────────────────────────────
log_info "Iniciando sesión en Docker Hub..."
echo "${DOCKER_PASS}" | docker login --username "${DOCKER_USER}" --password-stdin
log_success "Login exitoso."

# ── Build multi-arquitectura y Push en un solo paso ───────────────────────
# --platform linux/amd64,linux/arm64 → compatible con Fargate (amd64)
#                                       y Mac Apple Silicon (arm64)
# --push → sube directamente a Docker Hub (buildx no puede cargar
#           imágenes multi-arch al daemon local, solo hacer push)
echo ""
log_info "Construyendo imagen multi-arquitectura y subiendo a Docker Hub..."
log_info "  Plataformas: linux/amd64, linux/arm64"
log_info "  Imagen: ${FULL_IMAGE}:${IMAGE_TAG}"
echo ""

docker buildx build \
  --platform linux/amd64,linux/arm64 \
  --tag "${FULL_IMAGE}:${IMAGE_TAG}" \
  --tag "${FULL_IMAGE}:${DATE_TAG}" \
  --file Dockerfile \
  --push \
  .

log_success "Imagen multi-arquitectura subida correctamente."

# ── Limpiar builder ────────────────────────────────────────────────────────
docker buildx rm "${BUILDER_NAME}" &>/dev/null || true
docker logout &>/dev/null || true

# ── Verificar el manifest en Docker Hub ───────────────────────────────────
echo ""
log_info "Verificando arquitecturas publicadas..."
docker buildx imagetools inspect "${FULL_IMAGE}:${IMAGE_TAG}" | grep -E "Platform|Name" || true

# ── Resumen ────────────────────────────────────────────────────────────────
echo ""
echo -e "${BOLD}════════════════════════════════════════${NC}"
echo -e "${GREEN}✓ Build multi-arch y Push completados${NC}"
echo -e "${BOLD}════════════════════════════════════════${NC}"
echo ""
echo -e "  Arquitecturas incluidas:"
echo -e "  ${CYAN}linux/amd64${NC}  ← AWS Fargate, servidores Linux"
echo -e "  ${CYAN}linux/arm64${NC}  ← Mac Apple Silicon, AWS Graviton"
echo ""
echo -e "  Imagen disponible en:"
echo -e "  ${CYAN}https://hub.docker.com/r/${FULL_IMAGE}${NC}"
echo ""
echo -e "  Tags publicados:"
echo -e "  ${CYAN}${FULL_IMAGE}:${IMAGE_TAG}${NC}"
echo -e "  ${CYAN}${FULL_IMAGE}:${DATE_TAG}${NC}"
echo ""
echo -e "  Para desplegar localmente:"
echo -e "  ${YELLOW}./deploy-local.sh${NC}"
echo ""

