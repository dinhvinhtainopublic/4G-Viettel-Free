FROM debian:bookworm-slim

RUN apt-get update && \
    apt-get install -y --no-install-recommends \
        unzip wget curl ca-certificates && \
    rm -rf /var/lib/apt/lists/*

WORKDIR /app

# Download Xray-core
RUN wget -q https://github.com/XTLS/Xray-core/releases/download/v26.12.22/Xray-linux-64.zip && \
    unzip -o Xray-linux-64.zip && \
    chmod +x xray && \
    rm Xray-linux-64.zip

# Write Xray config
RUN echo "eyJsb2ciOnsibG9nbGV2ZWwiOiJ3YXJuaW5nIn0sImluYm91bmRzIjpbeyJwb3J0Ijo4MDgwLCJsaXN0ZW4iOiIxMjcuMC4wLjEiLCJwcm90b2NvbCI6InZsZXNzIiwic25pZmZpbmciOnsiZW5hYmxlZCI6dHJ1ZSwiZGVzdE92ZXJyaWRlIjpbImh0dHAiLCJ0bHMiLCJxdWljIl0sInJvdXRlT25seSI6dHJ1ZX0sInNldHRpbmdzIjp7ImNsaWVudHMiOlt7ImlkIjoiOTBkZmFkYzQtNzc5NS00MDQ1LWIxZTctMGY3YTJkYTZjMWZhIiwibGV2ZWwiOjB9XSwiZGVjcnlwdGlvbiI6Im5vbmUifSwic3RyZWFtU2V0dGluZ3MiOnsibmV0d29yayI6IndzIiwic2VjdXJpdHkiOiJub25lIiwid3NTZXR0aW5ncyI6eyJwYXRoIjoiL3ZpZXR0ZWwtMGQtY2RuIn19fV0sIm91dGJvdW5kcyI6W3sidGFnIjoiZGlyZWN0IiwicHJvdG9jb2wiOiJmcmVlZG9tIiwic2V0dGluZ3MiOnsiZG9tYWluU3RyYXRlZ3kiOiJVc2VJUHY0In19XSwiZG5zIjp7InNlcnZlcnMiOlsiaHR0cHMrbG9jYWw6Ly8xLjEuMS4xL2Rucy1xdWVyeSJdLCJxdWVyeVN0cmF0ZWd5IjoiVXNlSVAifX0=" \
    | base64 -d > config.json

# Download cloudflared
RUN wget -q https://github.com/cloudflare/cloudflared/releases/latest/download/cloudflared-linux-amd64 \
        -O /usr/local/bin/cloudflared && \
    chmod +x /usr/local/bin/cloudflared

COPY entrypoint.sh /app/entrypoint.sh
RUN chmod +x /app/entrypoint.sh

# Railway assigns PORT env var — Xray listens on 8080 internally,
# cloudflared tunnels it out, so we don't need to expose a real port.
EXPOSE 8080

ENTRYPOINT ["/app/entrypoint.sh"]
