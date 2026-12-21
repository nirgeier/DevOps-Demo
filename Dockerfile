# caddy branch image: Caddy web server
FROM caddy:alpine

LABEL org.opencontainers.image.source="https://github.com/nirgeier/DevOps-Demo" \
      org.opencontainers.image.description="DevOps-Demo static site served by Caddy"

COPY app/ /usr/share/caddy/

EXPOSE 80
