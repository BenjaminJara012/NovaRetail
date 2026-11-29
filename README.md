# NovaRetail

Sistema de comercio electrónico desarrollado mediante una arquitectura de microservicios utilizando Java, Spring Boot, Docker y servicios de Amazon Web Services (AWS).

## 1. Descripción del proyecto

NovaRetail es una aplicación backend orientada a la gestión de productos, usuarios, carritos de compra y pedidos.

El proyecto implementa una arquitectura de microservicios independientes, comunicación mediante API REST, contenerización, orquestación distribuida, escalabilidad horizontal y automatización de los procesos de integración y despliegue continuo (CI/CD).

La infraestructura se encuentra desplegada en AWS mediante instancias EC2 y Docker Swarm.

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

## 3. Arquitectura de microservicios

| Microservicio | Puerto | Base de datos | Responsabilidad |
|---|---|---|---|
| ms-productos | 8081 | PostgreSQL | Gestión de productos e inventario |
| ms-usuarios | 8082 | H2 | Gestión de usuarios |
| ms-carrito | 8083 | PostgreSQL | Gestión de carritos de compra |
| ms-pedidos | 8084 | H2 | Gestión de pedidos |

Cada microservicio mantiene responsabilidades independientes.

El microservicio `ms-carrito` se comunica con `ms-productos` mediante HTTP utilizando RestClient, para consultar información, precios y disponibilidad de los productos.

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

## 6. Clonar el repositorio

```bash
git clone https://github.com/BenjaminJara012/NovaRetail.git
cd NovaRetail
git checkout feature/ep3-docker
```

La rama `feature/ep3-docker` contiene la implementación de contenerización, infraestructura distribuida y CI/CD de la tercera evaluación, pendiente de integración definitiva en `develop`.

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

Durante la tercera evaluación, el despliegue automático se encuentra habilitado para la rama `feature/ep3-docker`, utilizando el entorno `aws-lab`.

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

## 19. Seguridad y limitaciones

- Las credenciales de AWS se almacenan mediante GitHub Secrets en el entorno de despliegue.
- El despliegue utiliza AWS Systems Manager, sin necesidad de habilitar SSH públicamente.
- Las contraseñas de PostgreSQL en AWS se mantienen en un archivo privado del servidor.
- Las bases de datos no publican sus puertos en el stack distribuido.
- Las credenciales de AWS Academy son temporales y deben renovarse cuando corresponda.
- Los microservicios de usuarios y pedidos utilizan H2 en memoria, por lo que sus datos pueden perderse al reiniciar o actualizar los contenedores.
- La recuperación automática de contenedores no implica alta disponibilidad completa de la infraestructura.
- El clúster dispone de un único Manager y las bases de datos PostgreSQL mantienen una sola réplica.

La integración definitiva de AWS SQS, Lambda y API Gateway corresponde a una etapa adicional del proyecto grupal.

## 20. Control de versiones

El proyecto utiliza Git y GitHub con una estrategia de ramas:

- `main`: rama principal.
- `develop`: rama de integración.
- `feature/*`: desarrollo de funcionalidades.

Los cambios se integran mediante Pull Requests.

## 21. Autores

Proyecto académico desarrollado en parejas para la asignatura Java: Diseño y Construcción de Soluciones Nativas en Nube.