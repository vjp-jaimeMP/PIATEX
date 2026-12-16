#!/bin/sh

# Generar certificados SSL para NovaHarvest.
# Se crean de nuevo cada vez que se ejecuta el script.

set -eu

mkdir -p nginx/certs

openssl req -x509 -nodes -days 400 -newkey rsa:2048 \
    -keyout nginx/certs/novaharvest.key \
    -out nginx/certs/novaharvest.crt \
    -subj "/CN=novaharvest.test" \
    -addext "subjectAltName=DNS:novaharvest.test,DNS:blog.novaharvest.test,DNS:localhost"

echo "Certificados generados correctamente."