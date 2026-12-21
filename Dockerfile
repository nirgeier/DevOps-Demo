# httpd branch image: Apache HTTP Server
FROM httpd:alpine

LABEL org.opencontainers.image.source="https://github.com/nirgeier/DevOps-Demo" \
      org.opencontainers.image.description="DevOps-Demo static site served by Apache httpd"

COPY app/ /usr/local/apache2/htdocs/

EXPOSE 80
