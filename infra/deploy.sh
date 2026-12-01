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

# Verificar la configuracion de SQS antes del despliegue
if [ -z "${SQS_QUEUE_URL:-}" ]; then
    echo "Error: SQS_QUEUE_URL no esta configurada"
    exit 1
fi

export SQS_QUEUE_URL

# Actualizar los servicios de Docker Swarm
echo "Desplegando NovaRetail: $IMAGE_TAG"

docker stack deploy \
    -c /opt/novaretail/docker-stack.aws.yml \
    novaretail


# Esperar la actualizacion de los microservicios
echo "Esperando la estabilizacion de Docker Swarm..."

for intento in $(seq 1 60); do

    PENDIENTES=0

    for servicio in ms-productos ms-carrito ms-usuarios ms-pedidos; do

        ESTADO=$(docker service inspect \
            --format '{{if .UpdateStatus}}{{.UpdateStatus.State}}{{else}}none{{end}}' \
            "novaretail_$servicio")

        case "$ESTADO" in
            completed|none)
                ;;
            paused|rollback_started|rollback_paused|rollback_completed)
                echo "Error actualizando $servicio: $ESTADO"
                exit 1
                ;;
            *)
                PENDIENTES=$((PENDIENTES + 1))
                ;;
        esac

    done

    if [ "$PENDIENTES" -eq 0 ]; then
        echo "Actualizacion completada"
        break
    fi

    sleep 5

done

if [ "$PENDIENTES" -ne 0 ]; then
    echo "Tiempo de espera agotado"
    exit 1
fi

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