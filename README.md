# NovaRetail

Sistema de comercio electrónico desarrollado mediante una arquitectura de microservicios utilizando Java, Spring Boot, Docker y servicios de Amazon Web Services (AWS).

## 1. Descripción del proyecto

NovaRetail es una aplicación backend orientada a la gestión de productos, usuarios, carritos de compra y pedidos.

El proyecto implementa una arquitectura de microservicios independientes, comunicación mediante API REST, contenerización, orquestación distribuida, escalabilidad horizontal y automatización de los procesos de integración y despliegue continuo (CI/CD).

La infraestructura se encuentra desplegada en AWS mediante instancias EC2 y Docker Swarm.

La arquitectura incorpora servicios serverless de AWS para el procesamiento asíncrono de pedidos mediante Amazon SQS, AWS Lambda y Amazon API Gateway, utilizando autenticación IAM y monitoreo mediante Amazon CloudWatch.

## 2. Tecnologías utilizadas

- Java 17 y Java 21.
- Spring Boot.
- Maven.
- Spring Data JPA / Hibernate.
- PostgreSQL 17.
- H2 Database.
- Docker.
- Docker Compose.
- Docker Swarm.
- GitHub Actions.
- GitHub Container Registry (GHCR).
- AWS EC2.
- AWS CloudFormation.
- AWS Systems Manager (SSM).
- AWS CLI.
- JUnit 5 y Mockito.
- Postman.
- Git y GitHub.
- Amazon SQS.
- AWS Lambda.
- Amazon API Gateway.
- AWS IAM.
- Amazon CloudWatch.
- AWS SDK para Java.
- Python 3.12.

## 3. Arquitectura de microservicios

| Microservicio | Puerto | Base de datos | Responsabilidad |
|---|---|---|---|
| ms-productos | 8081 | PostgreSQL | Gestión de productos e inventario |
| ms-usuarios | 8082 | H2 | Gestión de usuarios |
| ms-carrito | 8083 | PostgreSQL | Gestión de carritos de compra |
| ms-pedidos | 8084 | H2 | Gestión de pedidos |

Cada microservicio mantiene responsabilidades independientes.

El microservicio `ms-carrito` se comunica con `ms-productos` mediante HTTP utilizando RestClient, para consultar información, precios y disponibilidad de los productos.

El microservicio `ms-pedidos` publica eventos de creación de pedidos en Amazon SQS. Estos eventos son consumidos de forma asíncrona por AWS Lambda y registrados en Amazon CloudWatch.

Adicionalmente, Amazon API Gateway proporciona un endpoint protegido mediante AWS IAM para publicar eventos directamente en la cola SQS.

## 4. Estructura del repositorio

- `.github/workflows/ci-cd.yml`: pipeline de integración y despliegue continuo.
- `infra/cloudformation.yml`: definición de infraestructura AWS.
- `infra/docker-stack.aws.yml`: configuración de Docker Swarm en AWS.
- `infra/deploy.sh`: script de despliegue y validación automática.
- `ms-productos/`: microservicio de productos.
- `ms-carrito/`: microservicio de carritos.
- `ms-Usuarios/`: microservicio de usuarios.
- `ms-Pedidos/`: microservicio de pedidos.
- `docker-compose.yml`: entorno local contenerizado.
- `docker-stack.yml`: configuración local de Docker Swarm.
- `.gitattributes`: configuración de finales de línea para scripts Bash.
- `infra/serverless/provision.sh`: script de aprovisionamiento de SQS, Lambda y API Gateway.
- `infra/serverless/lambda_function.py`: función de procesamiento asíncrono de pedidos.
- `infra/serverless/README.md`: documentación de la arquitectura serverless.

## 5. Requisitos previos

Para ejecutar el proyecto localmente mediante contenedores:

- Git.
- Docker Desktop con Docker Compose.
- Postman (opcional).

Para ejecutar los microservicios directamente desde el código fuente:

- Java JDK 17 o 21, según el microservicio.
- Maven Wrapper incluido en los proyectos.

Para el despliegue en AWS:

- Cuenta o laboratorio AWS autorizado.
- AWS CLI.
- Permisos para utilizar EC2, CloudFormation y Systems Manager.
- Permisos para utilizar Amazon SQS, AWS Lambda, API Gateway, IAM y CloudWatch.
- Rol IAM `LabRole` disponible en AWS Academy.
- Bash y utilidad `zip` para ejecutar el aprovisionamiento serverless.

## 6. Clonar el repositorio

```bash
git clone https://github.com/BenjaminJara012/NovaRetail.git
cd NovaRetail
git checkout main
```

La rama `main` contiene la versión final integrada del proyecto, incluyendo los cuatro microservicios, contenerización, infraestructura distribuida, CI/CD y arquitectura serverless.

## 7. Ejecución local mediante Docker Compose

Desde la raíz del proyecto:

```bash
docker compose up -d --build
```

Este comando construye las imágenes e inicia los cuatro microservicios junto con las dos bases de datos PostgreSQL.

Para verificar el estado:

```bash
docker compose ps
```

Para consultar los registros:

```bash
docker compose logs -f
```

Para detener el entorno:

```bash
docker compose down
```

Los volúmenes de PostgreSQL se conservan mientras no se utilice la opción `-v`.

### Servicios disponibles

| Microservicio | URL local |
|---|---|
| Productos | http://localhost:8081/api/productos |
| Usuarios | http://localhost:8082/api/usuarios |
| Carrito | http://localhost:8083/api/carritos/1 |
| Pedidos | http://localhost:8084/api/pedidos |

La consulta de un carrito inexistente puede retornar HTTP 404 como parte de las reglas de negocio.

## 8. Ejecución desde el código fuente

Si se desea ejecutar productos y carrito sin contenerizar las aplicaciones, iniciar únicamente las bases de datos:

```bash
docker compose up -d postgres-productos postgres-carrito
```

Desde la carpeta de cada microservicio, ejecutar en Windows:

```powershell
.\mvnw.cmd spring-boot:run
```

Cada microservicio debe ejecutarse en una terminal independiente.

Para utilizar las funcionalidades del carrito, el microservicio de productos debe estar disponible.

## 9. Endpoints principales

### Productos

| Método | Endpoint | Descripción |
|---|---|---|
| GET | `/api/productos` | Listar productos |
| GET | `/api/productos/{id}` | Buscar producto |
| POST | `/api/productos` | Crear producto |
| PUT | `/api/productos/{id}` | Actualizar producto |
| DELETE | `/api/productos/{id}` | Eliminar producto |

### Carrito

| Método | Endpoint | Descripción |
|---|---|---|
| GET | `/api/carritos/{usuarioId}` | Consultar carrito |
| POST | `/api/carritos/{usuarioId}/items` | Agregar producto |
| PUT | `/api/carritos/{usuarioId}/items/{itemId}` | Actualizar cantidad |
| DELETE | `/api/carritos/{usuarioId}/items/{itemId}` | Eliminar producto |
| DELETE | `/api/carritos/{usuarioId}/items` | Vaciar carrito |

### Usuarios

| Método | Endpoint | Descripción |
|---|---|---|
| GET | `/api/usuarios` | Listar usuarios |
| GET | `/api/usuarios/{id}` | Buscar usuario |

### Pedidos

| Método | Endpoint | Descripción |
|---|---|---|
| GET | `/api/pedidos` | Listar pedidos |
| GET | `/api/pedidos/{id}` | Buscar pedido |
| POST | `/api/pedidos` | Crear pedido |
| PUT | `/api/pedidos/{id}` | Actualizar pedido |
| DELETE | `/api/pedidos/{id}` | Eliminar pedido |

## 10. Pruebas de integración

### Crear un producto

Método: POST

Endpoint: `/api/productos`

```json
{
  "nombre": "Notebook Lenovo",
  "descripcion": "Notebook de prueba",
  "precio": 499990,
  "stock": 20
}
```

### Agregar un producto al carrito

Método: POST

Endpoint: `/api/carritos/1/items`

```json
{
  "productoId": 1,
  "cantidad": 2
}
```

El identificador del producto debe corresponder al generado en la solicitud anterior.

Resultado esperado para este ejemplo:

- Precio unitario: 499990.
- Cantidad: 2.
- Total: 999980.

Estas pruebas permiten verificar la comunicación REST entre productos y carrito, así como la persistencia de información.

## 11. Pruebas unitarias

### Productos

Desde `ms-productos`:

```powershell
.\mvnw.cmd "-Dtest=ProductoServiceTest" test
```

### Carrito

Desde `ms-carrito`:

```powershell
.\mvnw.cmd "-Dtest=CarritoServiceTest" test
```

Se han implementado:

- 4 pruebas unitarias de productos.
- 5 pruebas unitarias de carrito.

Las pruebas utilizan JUnit 5 y Mockito.

Para compilar y ejecutar las pruebas de cada proyecto:

```powershell
.\mvnw.cmd clean verify
```

Las pruebas también se ejecutan automáticamente mediante GitHub Actions.

## 12. Contenerización con Docker

Los cuatro microservicios cuentan con Dockerfiles independientes que utilizan compilación multietapa.

La primera etapa utiliza Maven para generar el archivo JAR y la segunda utiliza una imagen Java Runtime para ejecutar la aplicación.

Cada microservicio dispone de su propio contenedor y configuración de entorno.

Docker Compose permite administrar el entorno local completo.

## 13. Orquestación local mediante Docker Swarm

Detener previamente Docker Compose para evitar conflictos de puertos:

```bash
docker compose down
```

Construir las imágenes locales:

```bash
docker compose build
```

Inicializar Docker Swarm, si todavía no se encuentra activo:

```bash
docker swarm init
```

Desplegar el stack:

```bash
docker stack deploy --resolve-image never -c docker-stack.yml novaretail
```

Consultar los servicios:

```bash
docker stack services novaretail
```

Consultar las tareas:

```bash
docker stack ps novaretail
```

### Escalabilidad horizontal

Los microservicios de productos y carrito admiten múltiples réplicas conectadas a sus respectivas bases de datos compartidas.

```bash
docker service scale novaretail_ms-productos=2
docker service scale novaretail_ms-carrito=2
```

Las bases de datos PostgreSQL mantienen una única réplica por servicio para evitar inconsistencias de almacenamiento.

Para eliminar el stack local:

```bash
docker stack rm novaretail
```

## 14. Infraestructura como código en AWS

El archivo `infra/cloudformation.yml` define la infraestructura necesaria para desplegar NovaRetail en AWS.

La infraestructura incluye:

- Dos instancias EC2.
- Sistema operativo Amazon Linux 2023.
- Instancias de tipo t3.medium por defecto.
- Grupo de seguridad para la comunicación interna.
- Volúmenes EBS cifrados.
- Instalación automática de Docker mediante User Data.
- Perfil de instancia compatible con AWS Systems Manager.

La plantilla recibe parámetros de VPC, subred, AMI y configuración de las instancias.

El aprovisionamiento se realiza mediante AWS CLI y CloudFormation.

## 15. Docker Swarm distribuido en AWS

La arquitectura distribuida utiliza dos instancias EC2:

### Nodo Manager

- Una réplica de ms-productos.
- Una réplica de ms-carrito.
- PostgreSQL de productos.
- PostgreSQL de carrito.

### Nodo Worker
 
- Una réplica de ms-productos.
- Una réplica de ms-carrito.
- Una réplica de ms-usuarios.
- Una réplica de ms-pedidos.

### Distribución de servicios

| Servicio | Réplicas |
|---|---|
| ms-productos | 2 |
| ms-carrito | 2 |
| ms-usuarios | 1 |
| ms-pedidos | 1 |
| PostgreSQL productos | 1 |
| PostgreSQL carrito | 1 |
| **Total** | **8** |

Los servicios se comunican mediante una red Overlay de Docker Swarm.

El mecanismo Routing Mesh permite acceder a los puertos publicados desde ambos nodos del clúster, sujeto a las reglas de red configuradas.

El archivo `infra/docker-stack.aws.yml` contiene la configuración del despliegue distribuido.

## 16. Integración y despliegue continuo (CI/CD)

El archivo `.github/workflows/ci-cd.yml` automatiza tres etapas principales.

### Etapa 1: Build y Test

- Descarga del código fuente.
- Configuración de Java.
- Compilación mediante Maven.
- Ejecución de pruebas disponibles.
- Almacenamiento de reportes como artefactos.

### Etapa 2: Docker Publish

- Construcción de las cuatro imágenes Docker.
- Publicación en GitHub Container Registry (GHCR).
- Versionado mediante el identificador SHA del commit.

### Etapa 3: Deploy AWS

- Autenticación mediante credenciales temporales.
- Conexión con AWS Systems Manager.
- Transferencia del archivo del stack y del script de despliegue.
- Actualización de los servicios Docker Swarm.
- Verificación del estado de actualización.
- Validación HTTP de los cuatro microservicios.

El script `infra/deploy.sh` realiza la actualización y las comprobaciones posteriores al despliegue.

El despliegue automático utiliza el entorno `aws-lab` de GitHub Actions. Durante las pruebas de integración se utilizó la rama `feature/ep3-integracion`.

El pipeline está configurado para realizar el despliegue automático desde la rama `main`.

El script `infra/deploy.sh` verifica que la variable `SQS_QUEUE_URL` esté configurada antes de actualizar los servicios Docker Swarm.

### Configuración de GitHub Actions

El entorno de despliegue requiere los siguientes secretos:

- `AWS_ACCESS_KEY_ID`
- `AWS_SECRET_ACCESS_KEY`
- `AWS_SESSION_TOKEN`

También requiere las siguientes variables:

- `AWS_REGION`
- `AWS_MANAGER_INSTANCE_ID`

Las credenciales no deben almacenarse directamente en el repositorio.

## 17. Validación del despliegue

Desde el nodo Manager de AWS:

```bash
sudo docker node ls
sudo docker stack services novaretail
sudo docker stack ps novaretail
```

Para comprobar la disponibilidad de las API:

```bash
curl -4 http://127.0.0.1:8081/api/productos
curl -4 http://127.0.0.1:8082/api/usuarios
curl -4 http://127.0.0.1:8083/api/carritos/1
curl -4 http://127.0.0.1:8084/api/pedidos
```

Se utiliza IPv4 explícitamente para evitar los problemas de conexión mediante localhost observados durante las pruebas en AWS.

## 18. Escalabilidad y recuperación automática

Se realizaron pruebas de escalabilidad horizontal en el entorno local y de recuperación automática de contenedores tanto localmente como en AWS.

Durante las pruebas se verificó:

- Distribución de réplicas entre Manager y Worker.
- Comunicación entre microservicios.
- Acceso a los servicios desde ambos nodos.
- Recuperación automática de una réplica detenida.
- Disponibilidad de la API en la consulta posterior al fallo.
- Conservación de los datos de productos y carrito.
- Actualización automatizada de imágenes mediante CI/CD.

### Resultados obtenidos

| Indicador | Resultado |
|---|---|
| Nodos EC2 activos | 2 |
| Servicios desplegados | 6 |
| Tareas en ejecución | 8/8 |
| Jobs exitosos del pipeline | 9/9 |
| Recuperación automática | Exitosa |
| Persistencia de productos y carrito | Verificada |

El pipeline correspondiente al commit `5c9e306` finalizó exitosamente.

Posteriormente se verificó que las cuatro aplicaciones utilizaban las nuevas imágenes, que las ocho tareas del stack se encontraban en ejecución y que los datos de PostgreSQL se conservaron.

### Despliegue integrado final

El pipeline correspondiente al commit `92c8f84` finalizó exitosamente, incorporando la integración entre Docker Swarm y los servicios serverless.

| Indicador | Resultado |
|---|---|
| Jobs exitosos | 9/9 |
| Duración total del pipeline | 3 minutos y 53 segundos |
| Duración del despliegue AWS | 1 minuto y 13 segundos |
| Tareas en ejecución | 8/8 |
| Integración SQS desde Docker Swarm | Exitosa |
| Procesamiento mediante Lambda | Exitoso |
| Registro de eventos en CloudWatch | Exitoso |
| Prueba mediante Postman | HTTP 200 OK |

Se verificó la publicación automática de un evento al crear un pedido desde el microservicio desplegado en AWS, comprobando la coincidencia del MessageId entre Spring Boot y CloudWatch.


## 19. Seguridad y limitaciones

- Las credenciales de AWS se almacenan mediante GitHub Secrets en el entorno de despliegue.
- El despliegue utiliza AWS Systems Manager, sin necesidad de habilitar SSH públicamente.
- Las contraseñas de PostgreSQL en AWS se mantienen en un archivo privado del servidor.
- Las bases de datos no publican sus puertos en el stack distribuido.
- Las credenciales de AWS Academy son temporales y deben renovarse cuando corresponda.
- Los microservicios de usuarios y pedidos utilizan H2 en memoria, por lo que sus datos pueden perderse al reiniciar o actualizar los contenedores.
- La recuperación automática de contenedores no implica alta disponibilidad completa de la infraestructura.
- El clúster dispone de un único Manager y las bases de datos PostgreSQL mantienen una sola réplica.

- API Gateway protege el endpoint de eventos mediante autenticación AWS IAM y firma SigV4.
- La cola SQS utiliza cifrado administrado por AWS SQS.
- Los contenedores desplegados en EC2 obtienen credenciales mediante el perfil de instancia IAM.
- API Gateway recibe eventos directamente en SQS y no actúa como puerta de entrada de los cuatro microservicios.
- Lambda procesa y registra los eventos, pero no modifica el estado de los pedidos en la base de datos.
- La persistencia del pedido y la publicación del evento no constituyen una operación atómica.
- El rol LabRole corresponde al entorno académico de AWS Academy. En producción se recomienda utilizar roles independientes con permisos de mínimo privilegio.

## 20. Control de versiones

El proyecto utiliza Git y GitHub con una estrategia de ramas:

- `main`: rama principal.
- `develop`: rama de integración.
- `feature/*`: desarrollo de funcionalidades.

Los cambios se integran mediante Pull Requests.

## 21. Autores

Proyecto académico desarrollado en parejas para la asignatura Java: Diseño y Construcción de Soluciones Nativas en Nube.

## 22. Arquitectura serverless

NovaRetail incorpora procesamiento asíncrono de eventos mediante servicios administrados de AWS.

### Flujos de comunicación

- Spring Boot en Docker Swarm → Amazon SQS → AWS Lambda → CloudWatch.
- Postman → API Gateway (AWS IAM) → Amazon SQS → AWS Lambda → CloudWatch.

### Aprovisionamiento

La infraestructura serverless puede aprovisionarse mediante el script:

```bash
bash infra/serverless/provision.sh
```

El script obtiene dinámicamente la información de la cuenta AWS, crea los recursos serverless y muestra las URLs necesarias para configurar el despliegue.

Está diseñado para un entorno nuevo y requiere permisos AWS suficientes y el rol LabRole existente.

### Resultados de integración

| Prueba | Resultado |
|---|---|
| Publicación directa en SQS | Exitosa |
| API Gateway sin autenticación | HTTP 403 |
| API Gateway con firma SigV4 | HTTP 200 |
| Creación de pedido desde Docker Swarm | HTTP 201 |
| Publicación automática desde Spring Boot | Exitosa |
| Prueba mediante Postman | HTTP 200 OK |
| Tiempo de respuesta Postman | 582 ms |
| Procesamiento Lambda del evento de Postman | 2,18 ms |
| Memoria utilizada por Lambda | 32 MB |

Para consultar las instrucciones detalladas de aprovisionamiento, configuración y pruebas, revisar la [documentación serverless](infra/serverless/README.md).
