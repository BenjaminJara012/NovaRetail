
#!/usr/bin/env bash
set -euo pipefail

# Configuracion general
export AWS_DEFAULT_REGION="${AWS_REGION:-us-east-1}"
REGION="$AWS_DEFAULT_REGION"
QUEUE_NAME="novaretail-pedidos"
FUNCTION_NAME="novaretail-procesar-pedido"
API_NAME="novaretail-api"
STAGE="prod"
ROLE_NAME="LabRole"

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# Obtener informacion de la cuenta y rol IAM
ACCOUNT_ID=$(aws sts get-caller-identity \
    --query Account --output text)

ROLE_ARN=$(aws iam get-role \
    --role-name "$ROLE_NAME" \
    --query Role.Arn --output text)

# Evitar duplicar recursos existentes
if aws lambda get-function \
    --function-name "$FUNCTION_NAME" >/dev/null 2>&1; then
    echo "La funcion Lambda ya existe. Aprovisionamiento cancelado."
    exit 1
fi

EXISTING_API=$(aws apigateway get-rest-apis \
    --query "items[?name=='${API_NAME}'].id | [0]" \
    --output text)

if [ "$EXISTING_API" != "None" ] && [ -n "$EXISTING_API" ]; then
    echo "API Gateway ya existe. Aprovisionamiento cancelado."
    exit 1
fi

# Crear cola SQS con cifrado administrado
echo "Creando cola SQS..."

QUEUE_URL=$(aws sqs create-queue \
    --queue-name "$QUEUE_NAME" \
    --attributes VisibilityTimeout=180,MessageRetentionPeriod=345600,SqsManagedSseEnabled=true \
    --query QueueUrl --output text)

QUEUE_ARN=$(aws sqs get-queue-attributes \
    --queue-url "$QUEUE_URL" \
    --attribute-names QueueArn \
    --query Attributes.QueueArn --output text)

# Empaquetar funcion Lambda
echo "Empaquetando funcion Lambda..."

TEMP_DIR=$(mktemp -d)
trap 'rm -rf "$TEMP_DIR"' EXIT

zip -j "$TEMP_DIR/lambda_function.zip" \
    "$SCRIPT_DIR/lambda_function.py"

# Crear funcion Lambda
echo "Creando funcion Lambda..."

aws lambda create-function \
    --function-name "$FUNCTION_NAME" \
    --runtime python3.12 \
    --role "$ROLE_ARN" \
    --handler lambda_function.lambda_handler \
    --zip-file "fileb://$TEMP_DIR/lambda_function.zip" \
    --timeout 30 \
    --memory-size 128 \
    --description "Procesamiento asincrono de pedidos NovaRetail"

aws lambda wait function-active-v2 \
    --function-name "$FUNCTION_NAME"

# Vincular SQS con Lambda
echo "Configurando consumidor de mensajes..."

aws lambda create-event-source-mapping \
    --function-name "$FUNCTION_NAME" \
    --event-source-arn "$QUEUE_ARN" \
    --batch-size 10 \
    --enabled

# Crear API Gateway regional
echo "Creando API Gateway..."

API_ID=$(aws apigateway create-rest-api \
    --name "$API_NAME" \
    --description "API de eventos NovaRetail" \
    --endpoint-configuration types=REGIONAL \
    --query id --output text)

ROOT_ID=$(aws apigateway get-resources \
    --rest-api-id "$API_ID" \
    --query "items[?path=='/'].id | [0]" \
    --output text)

EVENTOS_ID=$(aws apigateway create-resource \
    --rest-api-id "$API_ID" \
    --parent-id "$ROOT_ID" \
    --path-part eventos \
    --query id --output text)

PEDIDOS_ID=$(aws apigateway create-resource \
    --rest-api-id "$API_ID" \
    --parent-id "$EVENTOS_ID" \
    --path-part pedidos \
    --query id --output text)

# Proteger endpoint mediante AWS IAM
aws apigateway put-method \
    --rest-api-id "$API_ID" \
    --resource-id "$PEDIDOS_ID" \
    --http-method POST \
    --authorization-type AWS_IAM

# Integracion directa de API Gateway con SQS
aws apigateway put-integration \
    --rest-api-id "$API_ID" \
    --resource-id "$PEDIDOS_ID" \
    --http-method POST \
    --type AWS \
    --integration-http-method POST \
    --uri "arn:aws:apigateway:${REGION}:sqs:path/${ACCOUNT_ID}/${QUEUE_NAME}" \
    --credentials "$ROLE_ARN" \
    --request-parameters '{"integration.request.header.Content-Type":"'\''application/x-www-form-urlencoded'\''"}' \
    --request-templates '{"application/json":"Action=SendMessage&MessageBody=$util.urlEncode($input.body)"}' \
    --passthrough-behavior NEVER

# Configurar respuestas HTTP
aws apigateway put-method-response \
    --rest-api-id "$API_ID" \
    --resource-id "$PEDIDOS_ID" \
    --http-method POST \
    --status-code 200

aws apigateway put-integration-response \
    --rest-api-id "$API_ID" \
    --resource-id "$PEDIDOS_ID" \
    --http-method POST \
    --status-code 200 \
    --selection-pattern '2\d{2}'

aws apigateway put-method-response \
    --rest-api-id "$API_ID" \
    --resource-id "$PEDIDOS_ID" \
    --http-method POST \
    --status-code 500

aws apigateway put-integration-response \
    --rest-api-id "$API_ID" \
    --resource-id "$PEDIDOS_ID" \
    --http-method POST \
    --status-code 500

# Desplegar API Gateway
echo "Desplegando API Gateway..."

aws apigateway create-deployment \
    --rest-api-id "$API_ID" \
    --stage-name "$STAGE" \
    --description "Despliegue API eventos NovaRetail"

API_URL="https://${API_ID}.execute-api.${REGION}.amazonaws.com/${STAGE}/eventos/pedidos"

# Mostrar informacion para integrar Docker Swarm
echo ""
echo "Aprovisionamiento serverless finalizado"
echo "SQS_QUEUE_URL=$QUEUE_URL"
echo "SQS_QUEUE_ARN=$QUEUE_ARN"
echo "LAMBDA_FUNCTION=$FUNCTION_NAME"
echo "API_GATEWAY_URL=$API_URL"
echo "AWS_REGION=$REGION"
echo ""
echo "Configurar SQS_QUEUE_URL en /opt/novaretail/deploy.env"
