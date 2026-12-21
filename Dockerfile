# main branch image: nginx
# Other branches replace this file with their own dedicated Dockerfile
# (httpd, python, caddy).
FROM nginx:alpine

LABEL org.opencontainers.image.source="https://github.com/nirgeier/DevOps-Demo" \
      org.opencontainers.image.description="DevOps-Demo static site served by nginx"

COPY app/ /usr/share/nginx/html/

EXPOSE 80
