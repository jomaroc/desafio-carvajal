# Desafio 1 — Carvajal Digital DevOps Challenge

Dashboard web que consume dos APIs publicas y las muestra en una tabla con botones para actualizar cada tarjeta de forma independiente.

---

## Que hace la aplicacion

Al cargar la pagina se hacen dos llamadas automaticas a APIs externas:

| Seccion | API | Que muestra |
|---------|-----|-------------|
| Joke | [JokeAPI](https://v2.jokeapi.dev/joke/Programming?type=single) | Chiste de programacion en ingles |
| Fox | [RandomFox](https://randomfox.ca/floof/) | Foto aleatoria de un zorro |

Cada seccion tiene un boton para pedir un nuevo dato sin recargar la pagina. Mientras carga muestra un GIF de espera.

---

## Estructura del proyecto

```
desafio1/
├── index.html            <- Estructura HTML del dashboard (tabla de dos columnas)
├── css/
│   └── style.css         <- Estilos: layout de tabla, div del chiste, imagen del zorro
├── js/
│   └── script.js         <- Logica: fetch a las dos APIs, manejo de errores, loader
├── images/
│   └── loader.gif        <- GIF que se muestra mientras carga cada API
├── nginx.conf            <- Configuracion de nginx: gzip, headers de seguridad, cache
├── Dockerfile            <- Imagen basada en nginx:alpine, copia los estaticos
├── build-and-push.sh     <- Script: construye imagen multi-arch y sube a Docker Hub
└── deploy-local.sh       <- Script: descarga imagen de Docker Hub y lanza el container
```

---

## Como funciona internamente

```
Navegador
    |
    v
Docker container
  nginx (puerto 80)
    |-- index.html
    |-- css/style.css
    |-- js/script.js  ---fetch()--> JokeAPI  (v2.jokeapi.dev)
    |                 ---fetch()--> RandomFox (randomfox.ca)
    |-- images/loader.gif
```

La aplicacion es completamente estatica. nginx sirve los archivos y el navegador hace las llamadas a las APIs directamente. No hay backend propio.

---

## Prerequisitos

- [Docker](https://docs.docker.com/get-docker/) instalado y corriendo
- Cuenta en [Docker Hub](https://hub.docker.com/signup)
- Conexion a internet (para consumir las APIs)

---

## Uso

### 1. Dar permisos a los scripts

```bash
chmod +x build-and-push.sh deploy-local.sh
```

### 2. Construir y subir la imagen a Docker Hub

```bash
./build-and-push.sh
```

El script pedira:
- **Usuario** de Docker Hub
- **Password** o Access Token

La imagen se sube con dos tags:
- `tuusuario/devboard-carvajal:latest`
- `tuusuario/devboard-carvajal:YYYYMMDD-HHMMSS`

Para pasar las credenciales sin interaccion (CI/CD):

```bash
DOCKER_USER=miusuario DOCKER_PASS=mi_token ./build-and-push.sh
```

> La imagen se construye para `linux/amd64` y `linux/arm64` usando Docker Buildx,
> lo que garantiza compatibilidad con AWS Fargate y Mac Apple Silicon. 
>Esto sucedió al momento de construir la imagen en una MAC e intentar desplegarlo en ECS, no era compatible.
### 3. Desplegar localmente

```bash
./deploy-local.sh
```

Al terminar muestra:

```
Accede a la aplicacion en tu navegador:

  http://localhost:8080
```

Para usar un puerto diferente:

```bash
HOST_PORT=3000 ./deploy-local.sh
```

---

## Variables de entorno de los scripts

| Variable | Default | Descripcion |
|----------|---------|-------------|
| `DOCKER_USER` | (interactivo) | Usuario de Docker Hub |
| `DOCKER_PASS` | (interactivo) | Password o Access Token |
| `HOST_PORT` | `8080` | Puerto del host para el container |

---

## Comandos Docker utiles

```bash
# Ver logs en tiempo real
docker logs -f devboard-app

# Ver estado del container
docker ps

# Detener el container
docker stop devboard-app

# Eliminar el container
docker rm devboard-app

# Reconstruir sin cache (si modificas el codigo)
docker build --no-cache -t tuusuario/devboard-carvajal .
```

---

## Imagen en Docker Hub

```bash
docker pull tuusuario/devboard-carvajal:latest
```

Reemplaza `tuusuario` con tu usuario de Docker Hub.

---

*Carvajal Digital · DevOps Challenge*
