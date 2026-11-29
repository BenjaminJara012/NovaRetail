#!/usr/bin/env bash

set -euo pipefail

# Validar la version de las imagenes
if [ "$#" -ne 1 ]; then
    echo "Uso: deploy.sh IMAGE_TAG"
    exit 1
fi

export IMAGE_TAG="$1"

# Cargar configuracion privada del servidor
source /opt/novaretail/deploy.env

# Actualizar los servicios de Docker Swarm
echo "Desplegando NovaRetail: $IMAGE_TAG"

docker stack deploy \
    --detach=false \
    -c /opt/novaretail/docker-stack.aws.yml \
    novaretail

# Mostrar estado de los servicios
docker stack services novaretail

# Validar disponibilidad de las API
echo "Verificando microservicios..."

for endpoint in \
    "8081/api/productos" \
    "8082/api/usuarios" \
    "8084/api/pedidos"
do
    curl -4 --fail --silent --show-error \
        --retry 15 \
        --retry-all-errors \
        --retry-delay 5 \
        --max-time 10 \
        "http://127.0.0.1:$endpoint" > /dev/null

    echo "API disponible: $endpoint"
done

# Validar carrito (200 o 404 son respuestas esperadas)
STATUS=$(curl -4 -sS \
    --max-time 15 \
    -o /dev/null \
    -w "%{http_code}" \
    http://127.0.0.1:8083/api/carritos/1)

if [ "$STATUS" != "200" ] && [ "$STATUS" != "404" ]; then
    echo "Error en API carrito: HTTP $STATUS"
    exit 1
fi

echo "API carrito disponible: HTTP $STATUS"

echo "Despliegue y validaciones completados"