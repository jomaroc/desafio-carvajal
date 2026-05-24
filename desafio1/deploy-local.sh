#!/usr/bin/env bash
# =============================================================================
# deploy-local.sh — Desafío 1 · Carvajal Digital
#
# QUÉ HACE:
#   1. Pide el usuario de Docker Hub (o lo lee de variable de entorno)
#   2. Descarga la imagen desde Docker Hub (siempre la versión más reciente)
#   3. Detiene y elimina cualquier contenedor previo con el mismo nombre
#   4. Lanza el contenedor en el puerto indicado
#   5. Muestra la URL para abrir en el navegador
#
# USO:
#   chmod +x deploy-local.sh
#   ./deploy-local.sh
#
#   O con variables:
#   DOCKER_USER=miusuario HOST_PORT=8080 ./deploy-local.sh
# =============================================================================

set -euo pipefail

# ── Colores ────────────────────────────────────────────────────────────────
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
CYAN='\033[0;36m'
BOLD='\033[1m'
NC='\033[0m'

# ── Configuración ──────────────────────────────────────────────────────────
IMAGE_NAME="devboard-carvajal"
IMAGE_TAG="latest"
CONTAINER_NAME="devboard-app"
HOST_PORT="${HOST_PORT:-8080}"      # Puerto en el host (default: 8080)
CONTAINER_PORT="80"                  # Puerto interno de nginx

log_info()    { echo -e "${CYAN}[INFO]${NC}  $*"; }
log_success() { echo -e "${GREEN}[OK]${NC}    $*"; }
log_warn()    { echo -e "${YELLOW}[WARN]${NC}  $*"; }
log_error()   { echo -e "${RED}[ERROR]${NC} $*" >&2; }

# ── Banner ─────────────────────────────────────────────────────────────────
echo -e "${BOLD}"
echo "╔═══════════════════════════════════════════╗"
echo "║   Carvajal Digital — Deploy Local          ║"
echo "╚═══════════════════════════════════════════╝"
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
log_success "Docker disponible."

# ── Usuario de Docker Hub ──────────────────────────────────────────────────
if [[ -z "${DOCKER_USER:-}" ]]; then
  echo ""
  read -rp "$(echo -e "${CYAN}Usuario de Docker Hub (para la imagen):${NC} ")" DOCKER_USER
fi

FULL_IMAGE="${DOCKER_USER}/${IMAGE_NAME}:${IMAGE_TAG}"

# ── Descargar imagen (pull forzado) ───────────────────────────────────────
echo ""
log_info "Descargando imagen desde Docker Hub..."
log_info "  ${FULL_IMAGE}"
echo ""

docker pull "${FULL_IMAGE}"
log_success "Imagen descargada."

# ── Detener y eliminar contenedor previo ───────────────────────────────────
echo ""
if docker ps -a --format '{{.Names}}' | grep -q "^${CONTAINER_NAME}$"; then
  log_warn "Contenedor '${CONTAINER_NAME}' ya existe. Deteniéndolo..."
  docker stop "${CONTAINER_NAME}" &>/dev/null || true
  docker rm   "${CONTAINER_NAME}" &>/dev/null || true
  log_success "Contenedor anterior eliminado."
fi

# ── Verificar que el puerto esté libre ────────────────────────────────────
if lsof -i ":${HOST_PORT}" &>/dev/null 2>&1; then
  log_warn "El puerto ${HOST_PORT} está en uso. Intentando con ${HOST_PORT}1..."
  HOST_PORT="${HOST_PORT}1"
fi

# ── Lanzar el contenedor ───────────────────────────────────────────────────
log_info "Lanzando contenedor '${CONTAINER_NAME}' en puerto ${HOST_PORT}..."
echo ""

docker run \
  --detach \
  --name "${CONTAINER_NAME}" \
  --publish "${HOST_PORT}:${CONTAINER_PORT}" \
  --restart unless-stopped \
  "${FULL_IMAGE}"

# ── Esperar a que el contenedor esté listo ─────────────────────────────────
log_info "Esperando que el servicio esté listo..."
sleep 2

# Verificar que sigue corriendo
if ! docker ps --format '{{.Names}}' | grep -q "^${CONTAINER_NAME}$"; then
  log_error "El contenedor se detuvo inesperadamente."
  log_error "Revisa los logs con: docker logs ${CONTAINER_NAME}"
  exit 1
fi

log_success "Contenedor corriendo correctamente."

# ── Output final ───────────────────────────────────────────────────────────
echo ""
echo -e "${BOLD}════════════════════════════════════════════════${NC}"
echo -e "${GREEN}✓ Despliegue completado exitosamente${NC}"
echo -e "${BOLD}════════════════════════════════════════════════${NC}"
echo ""
echo -e "  ${BOLD}Accede a la aplicación en tu navegador:${NC}"
echo ""
echo -e "  ${CYAN}${BOLD}http://localhost:${HOST_PORT}${NC}"
echo ""
echo -e "  Comandos útiles:"
echo -e "  ${YELLOW}docker logs -f ${CONTAINER_NAME}${NC}   ← ver logs en tiempo real"
echo -e "  ${YELLOW}docker stop ${CONTAINER_NAME}${NC}       ← detener el contenedor"
echo -e "  ${YELLOW}docker rm ${CONTAINER_NAME}${NC}         ← eliminar el contenedor"
echo ""
