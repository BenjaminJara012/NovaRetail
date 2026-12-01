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

## Aprovisionamiento automatizado

Desde la raíz del repositorio, utilizando AWS CloudShell o un entorno Bash con AWS CLI configurado:

```bash
bash infra/serverless/provision.sh
```

El script automatiza:

- Obtención del identificador de cuenta AWS y ARN del rol IAM.
- Creación de la cola SQS con cifrado administrado.
- Empaquetado y creación de la función Lambda.
- Configuración del origen de eventos SQS.
- Creación de API Gateway regional.
- Configuración de autenticación AWS IAM.
- Integración directa de API Gateway con SQS.
- Despliegue de la etapa prod.

Al finalizar, muestra la URL de la cola SQS y el endpoint de API Gateway.

Los comandos de aprovisionamiento fueron ejecutados y validados individualmente en AWS. El script consolidado fue validado sintácticamente mediante Bash.

No debe ejecutarse sobre un entorno que ya tenga estos recursos desplegados. El script no implementa recuperación automática ante aprovisionamientos parciales.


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

## Integración con Docker Swarm

El archivo `infra/docker-stack.aws.yml` configura las variables de entorno del microservicio de pedidos:

```yaml
AWS_REGION: us-east-1
SQS_ENABLED: "true"
SQS_QUEUE_URL: ${SQS_QUEUE_URL}
```

En el nodo Manager se debe incorporar la URL de la cola correspondiente al entorno en el archivo privado `/opt/novaretail/deploy.env`:

```bash
export SQS_QUEUE_URL=<URL_DE_LA_COLA>
```

El archivo debe mantener permisos 600 y no debe almacenarse en el repositorio.

El pipeline CI/CD utiliza el script `infra/deploy.sh` para cargar esta configuración y actualizar los servicios Docker Swarm.

Las instancias EC2 utilizan el perfil IAM del laboratorio para permitir que el SDK de AWS publique mensajes sin almacenar credenciales directamente en los contenedores.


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

### Pruebas del entorno distribuido integrado

| Prueba | Resultado |
|---|---|
| Despliegue integrado mediante GitHub Actions | 9/9 jobs exitosos |
| Servicios Docker Swarm | 8/8 tareas activas |
| Publicación directa en SQS (evento 100) | Exitosa |
| API Gateway sin autenticación (evento 101) | HTTP 403 |
| API Gateway con SigV4 (evento 102) | HTTP 200 |
| Creación de pedido desde Docker Swarm (pedido 1) | HTTP 201 |
| Publicación automática del pedido 1 en SQS | Exitosa |
| Procesamiento Lambda del pedido 1 | 1,99 ms |
| Postman con autenticación IAM (evento 103) | HTTP 200 |
| Tiempo de respuesta Postman | 582 ms |
| Procesamiento Lambda del evento 103 | 2,18 ms |
| Memoria utilizada por Lambda | 32 MB |

Se verificó la coincidencia de los identificadores MessageId entre los productores de eventos y los registros de CloudWatch.

Las pruebas mediante API Gateway publican eventos directamente en SQS y no crean registros en la base de datos del microservicio de pedidos.


## Seguridad

API Gateway utiliza autenticación AWS IAM para rechazar solicitudes sin credenciales válidas. Las solicitudes autorizadas utilizan firma SigV4 y credenciales temporales de AWS Academy.

La cola SQS utiliza cifrado administrado por SQS.

## Limitaciones

La implementación fue validada inicialmente en un entorno local conectado a AWS Academy y posteriormente integrada en la infraestructura distribuida de Docker Swarm sobre EC2.

El aprovisionamiento serverless utiliza los permisos y el rol IAM disponibles en el laboratorio académico.

API Gateway recibe eventos directamente en SQS y no expone todavía los cuatro microservicios.

Lambda procesa y registra los eventos, pero no actualiza el estado de los pedidos en la base de datos.

La persistencia del pedido y la publicación del mensaje no constituyen una operación atómica. Una implementación productiva debería considerar reintentos, idempotencia y el patrón Transactional Outbox.

## Conclusión

Se implementó y validó una arquitectura integrada que combina microservicios Spring Boot, Docker Swarm sobre AWS EC2 y servicios serverless de AWS.

La creación de pedidos genera eventos asíncronos mediante Amazon SQS, procesados por AWS Lambda y registrados en CloudWatch.

También se verificó la publicación segura de eventos mediante API Gateway, autenticación IAM y Postman, junto con el despliegue automatizado mediante GitHub Actions.
