# NovaRetail — Arquitectura Serverless

## Objetivo

Implementar mensajería asíncrona para el microservicio de pedidos mediante servicios administrados de AWS, incorporando seguridad, procesamiento de eventos y monitoreo.

## Tecnologías utilizadas

- Java 17.
- Spring Boot.
- AWS SDK para Java.
- Amazon SQS.
- AWS Lambda con Python 3.12.
- Amazon API Gateway.
- AWS IAM.
- Amazon CloudWatch.
- Postman.

## Recursos implementados

| Recurso | Configuración |
|---|---|
| Región | us-east-1 |
| Cola SQS | novaretail-pedidos |
| Tipo de cola | Standard |
| Lambda | novaretail-procesar-pedido |
| Memoria Lambda | 128 MB |
| Timeout Lambda | 30 segundos |
| API Gateway | novaretail-api |
| Etapa | prod |
| Método | POST |
| Ruta | /eventos/pedidos |
| Autenticación | AWS_IAM |
| Firma de solicitudes | AWS Signature Version 4 |

## Arquitectura

Flujo 1: Spring Boot → Amazon SQS → AWS Lambda → CloudWatch.

Flujo 2: Postman → API Gateway → Amazon SQS → AWS Lambda → CloudWatch.

## Configuración del microservicio

El microservicio de pedidos utiliza las siguientes variables de entorno:

- AWS_REGION: us-east-1.
- SQS_ENABLED: true.
- SQS_QUEUE_URL: URL de la cola SQS correspondiente al entorno.

Las credenciales de AWS se obtienen mediante la cadena de proveedores de credenciales del SDK. No deben almacenarse en el repositorio.

La integración SQS está desactivada por defecto para permitir la ejecución local y las pruebas automatizadas sin depender de AWS.

## Resultados de las pruebas

Pruebas realizadas el 30 de noviembre de 2026.

| Prueba | Resultado |
|---|---|
| Compilación Maven | BUILD SUCCESS |
| Creación de pedido desde Java | Exitosa |
| Publicación automática en SQS | Exitosa |
| Procesamiento Lambda del pedido 1 | Exitoso |
| API Gateway sin autenticación | HTTP 403 |
| API Gateway con autenticación IAM | HTTP 200 |
| Prueba mediante Postman | HTTP 200 OK |
| Tiempo de respuesta Postman | 227 ms |
| Procesamiento Lambda del pedido 102 | 2 ms |
| Memoria utilizada por Lambda | 32 MB |
| Registro de eventos en CloudWatch | Exitoso |

## Seguridad

API Gateway utiliza autenticación AWS IAM para rechazar solicitudes sin credenciales válidas. Las solicitudes autorizadas utilizan firma SigV4 y credenciales temporales de AWS Academy.

La cola SQS utiliza cifrado administrado por SQS.

## Limitaciones y trabajo pendiente

La implementación fue validada en un entorno local conectado a AWS Academy.

La integración definitiva con Docker Swarm y EC2 requiere configurar los recursos y permisos correspondientes al entorno de despliegue grupal.

API Gateway recibe eventos directamente en SQS y no expone todavía los cuatro microservicios.

Lambda procesa y registra los eventos, pero no actualiza el estado de los pedidos en la base de datos.

La persistencia del pedido y la publicación del mensaje no constituyen una operación atómica. Una implementación productiva debería considerar reintentos, idempotencia y el patrón Transactional Outbox.

## Conclusión

Se validó la comunicación asíncrona mediante SQS y Lambda, junto con la recepción segura de eventos mediante API Gateway, autenticación IAM y monitoreo mediante CloudWatch.