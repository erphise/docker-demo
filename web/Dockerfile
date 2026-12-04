FROM nginx:stable-alpine

LABEL org.opencontainers.image.title="thd-expo-web" \
      org.opencontainers.image.description="Demo Docker Feria"

COPY nginx.conf /etc/nginx/conf.d/default.conf

COPY html/ /usr/share/nginx/html/

EXPOSE 80
