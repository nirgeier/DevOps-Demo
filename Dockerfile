# python branch image: Python built-in HTTP server
FROM python:3.12-alpine

LABEL org.opencontainers.image.source="https://github.com/nirgeier/DevOps-Demo" \
      org.opencontainers.image.description="DevOps-Demo static site served by python http.server"

WORKDIR /app
COPY app/ ./

EXPOSE 8000
CMD ["python", "-m", "http.server", "8000"]
