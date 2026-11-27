# ------------------------------------------------------------------
# THD Expo - Demo Docker (ASIX RA2)
# Receta para construir la imagen de nuestra web.
# Flujo: código + dependencias -> Dockerfile -> imagen -> contenedor
# ------------------------------------------------------------------

# 1) Partimos de una imagen oficial y ligera: servidor web nginx sobre Alpine Linux.
#    No instalamos nada a mano: la dependencia (nginx) ya viene empaquetada.
FROM nginx:stable-alpine

# 2) Metadatos (estándar OCI): quién, qué y para qué.
LABEL org.opencontainers.image.title="thd-expo-web" \
      org.opencontainers.image.description="Demo de Docker para la feria THD (ASIX RA2)"

# 3) Sustituimos la configuración por defecto de nginx por la nuestra.
COPY nginx.conf /etc/nginx/conf.d/default.conf

# 4) Copiamos nuestra aplicación (la página web) dentro de la imagen.
COPY html/ /usr/share/nginx/html/

# 5) Documentamos el puerto en el que escucha la aplicación dentro del contenedor.
EXPOSE 80

# El comando de arranque (nginx en primer plano) se hereda de la imagen base.
