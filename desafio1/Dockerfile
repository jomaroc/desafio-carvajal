# ─────────────────────────────────────────────────────────────────────────────
# Dockerfile — Desafío 1 · Carvajal Digital
#
# Imagen base: nginx:alpine
# Sirve la app como archivos estáticos (HTML + CSS + JS).
# ─────────────────────────────────────────────────────────────────────────────

FROM nginx:alpine

# Metadatos de la imagen
LABEL maintainer="Carvajal Digital DevOps Challenge"
LABEL description="Dashboard que consume JokeAPI y RandomFox"
LABEL version="1.0.0"

# Elimina la config por defecto de nginx para usar la nuestra
RUN rm -rf /usr/share/nginx/html/*

# Copiamos los archivos del proyecto al directorio de nginx
COPY index.html  /usr/share/nginx/html/
COPY css/style.css   /usr/share/nginx/html/css/style.css
COPY js/script.js      /usr/share/nginx/html/js/script.js
COPY images /usr/share/nginx/html/images

# Configuración personalizada de nginx
# - Habilita gzip para mejor performance
# - Agrega headers de seguridad básicos
COPY nginx.conf /etc/nginx/conf.d/default.conf

# El puerto 80 es el que expone nginx internamente
# (al correr el container se mapea al puerto del host)
EXPOSE 80

# nginx se inicia en foreground para que Docker lo gestione correctamente
CMD ["nginx", "-g", "daemon off;"]
