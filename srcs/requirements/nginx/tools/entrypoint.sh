#!/bin/sh
set -eu

CRT=/etc/nginx/ssl/inception.crt
KEY=/etc/nginx/ssl/inception.key

if [ ! -f "$CRT" ] || [ ! -f "$KEY" ]; then
  echo "[nginx] Generating self-signed certificate..."
  openssl req -x509 -nodes -newkey rsa:2048 \
    -keyout "$KEY" \
    -out "$CRT" \
    -days 365 \
    -subj "/C=FR/ST=IDF/L=Paris/O=42/OU=Inception/CN=localhost" >/dev/null 2>&1
fi

echo "[nginx] Starting..."
exec nginx -g "daemon off;"
