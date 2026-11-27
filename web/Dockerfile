FROM nginx:stable-alpine

LABEL org.opencontainers.image.title="thd-expo-web" \
      org.opencontainers.image.description="Demo de Docker para la feria THD (ASIX RA2)"

COPY nginx.conf /etc/nginx/conf.d/default.conf

COPY html/ /usr/share/nginx/html/

EXPOSE 80
