# NovaHarvest – Proyecto UT2

**IES Valle del Jerte · Curso 2026-2027**

NovaHarvest es una aplicación web para una cooperativa agrícola del Valle del Jerte. Su objetivo es conectar a los productores locales con compradores interesados en aprovechar los excedentes agrícolas.

El proyecto está desarrollado con Docker Compose y utiliza Nginx, PHP-FPM, MariaDB, Adminer y WordPress.

---

## 1. Descripción del proyecto

NovaHarvest permite consultar los excedentes agrícolas disponibles y conocer información sobre los productores locales. Además, incorpora un diario basado en WordPress para publicar noticias, recetas e información sobre los productores.

El proyecto se organiza en diferentes servicios:

- **Nginx:** servidor web y gestión de HTTPS.
- **PHP-FPM:** ejecución de los archivos PHP.
- **MariaDB:** almacenamiento de los datos.
- **Adminer:** administración de las bases de datos.
- **WordPress:** gestión del diario de NovaHarvest.
- **WP-CLI:** instalación y configuración automática de WordPress.

## 2. Arquitectura del proyecto

### 2.1. Servicios utilizados

| Servicio | Imagen | Función |
|---|---|---|
| Nginx | nginx:1.27-alpine | Servidor web y HTTPS |
| PHP-FPM | Imagen propia | Ejecuta los archivos PHP |
| MariaDB | mariadb:11 | Almacena los datos |
| Adminer | adminer:5 | Administración de las bases de datos |
| WordPress | wordpress:6-php8.3-fpm-alpine | Diario de NovaHarvest |
| WP-CLI | wordpress:cli-php8.3 | Administración de WordPress |

### 2.2. Puertos

| Servicio | Puerto interno | Puerto del equipo |
|---|---:|---:|
| Nginx HTTP | 80 | 80 |
| Nginx HTTPS | 443 | 443 |
| PHP-FPM | 9000 | No publicado |
| MariaDB | 3306 | No publicado |
| Adminer | 8080 | 127.0.0.1:8081 |
| WordPress | 9000 | No publicado |

PHP-FPM, MariaDB y WordPress no publican sus puertos directamente al exterior. El acceso web se realiza a través de Nginx.

### 2.3. Volúmenes

| Volumen | Función |
|---|---|
| `dbdata` | Guarda los datos de MariaDB |
| `wp_html` | Guarda los archivos de WordPress |
| `./web` | Archivos de la página principal |
| `./nginx/conf.d` | Configuración de Nginx |
| `./nginx/certs` | Certificados HTTPS |
| `./wordpress/uploads.ini` | Límites de PHP para WordPress |

Los volúmenes permiten conservar los datos aunque se detengan o se vuelvan a crear los contenedores.

## 3. Instalación y arranque

### 3.1. Requisitos previos

Para ejecutar el proyecto se necesita:

- Docker.
- Docker Compose.
- OpenSSL.
- Un navegador web.

No es necesario instalar PHP, MariaDB ni WordPress directamente en el equipo.

### 3.2. Descargar el repositorio

Clonar el repositorio:

```bash
git clone https://github.com/vjp-jaimeMP/PIATEX.git
```

Entrar en la carpeta del proyecto:

```bash
cd NovaHarvest
```

### 3.3. Configurar las variables de entorno

Crear el archivo `.env` a partir del archivo de ejemplo:

```bash
cp .env.example .env
```

Editar el archivo `.env` y establecer las contraseñas propias para las bases de datos y WordPress.

El archivo `.env` contiene las variables necesarias para configurar los servicios, entre ellas:

| Variable | Función |
|---|---|
| `DB_NAME` | Nombre de la base de datos principal |
| `DB_USER` | Usuario de la aplicación |
| `DB_PASS` | Contraseña de la aplicación |
| `DB_ROOT_PASSWORD` | Contraseña de root de MariaDB |
| `WP_DB_NAME` | Nombre de la base de datos de WordPress |
| `WP_DB_USER` | Usuario de WordPress |
| `WP_DB_PASS` | Contraseña de WordPress |
| `WP_URL` | Dirección del diario |
| `WP_TITLE` | Título del sitio |
| `WP_ADMIN_USER` | Usuario administrador |
| `WP_ADMIN_PASS` | Contraseña del administrador |
| `WP_ADMIN_EMAIL` | Correo del administrador |

El archivo `.env` no se sube al repositorio porque contiene información privada.

### 3.4. Generar los certificados HTTPS

Ejecutar el script de generación de certificados:

```bash
./scripts/generar-certificados.sh
```

El script crea la carpeta `nginx/certs/` y genera los archivos necesarios:

- `novaharvest.crt`: certificado digital.
- `novaharvest.key`: clave privada.

Los certificados se utilizan para habilitar HTTPS en los dominios del proyecto.

### 3.5. Configurar los dominios locales

Añadir la siguiente línea al archivo `/etc/hosts` del equipo:

```text
127.0.0.1 novaharvest.test blog.novaharvest.test
```

Esto permite acceder a la página principal y al diario utilizando sus nombres de dominio.

### 3.6. Construir y arrancar los contenedores

Desde la carpeta principal del proyecto ejecutar:

```bash
docker compose up -d --build --wait
```

Este comando construye las imágenes necesarias y arranca los servicios, esperando a que las comprobaciones de disponibilidad se completen.

Para comprobar el estado de los contenedores:

```bash
docker compose ps
```

### 3.7. Instalar y configurar WordPress

Una vez arrancados los servicios, ejecutar:

```bash
./scripts/instalar-wordpress.sh
```

Este script utiliza WP-CLI para instalar y configurar automáticamente WordPress.

También configura el idioma, la zona horaria, los enlaces permanentes, el tema y el contenido inicial del diario.

El instalador comprueba si WordPress ya está instalado para evitar repetir la creación del contenido en ejecuciones posteriores.

## 4. Direcciones de acceso

| Servicio | Dirección |
|---|---|
| Página principal | https://novaharvest.test |
| Diario | https://blog.novaharvest.test |
| Administración de WordPress | https://blog.novaharvest.test/wp-admin |
| Adminer | http://localhost:8081 |

Al acceder por primera vez a HTTPS, el navegador puede mostrar un aviso porque se utiliza un certificado autofirmado. Es necesario aceptar la excepción para continuar en el entorno de pruebas.

Las peticiones HTTP se redirigen automáticamente a HTTPS.

## 5. Configuración de WordPress

### 5.1. Ajustes generales

WordPress se configura automáticamente mediante el script `scripts/instalar-wordpress.sh`.

| Ajuste | Configuración |
|---|---|
| Título del sitio | NovaHarvest |
| Idioma | Español |
| Zona horaria | Europe/Madrid |
| Formato de fecha | Día, mes y año |
| Formato de hora | 24 horas |
| Primer día de la semana | Lunes |
| Descripción | Excedentes del Valle del Jerte, sin desperdicio |
| Enlaces permanentes | `/%postname%/` |
| Visibilidad en buscadores | Se desaconseja la indexación |
| Moderación de comentarios | Activada |
| Registro de usuarios | Desactivado |
| Pingbacks y trackbacks | Desactivados |

### 5.2. Tema y plugins

Se utiliza el tema **Twenty Twenty-Five**.

También se eliminan los plugins de ejemplo Akismet y Hello Dolly, junto con los demás temas que no se utilizan.

### 5.3. Categorías

El diario incluye las siguientes categorías:

| Categoría | Slug |
|---|---|
| Noticias | `noticias` |
| Recetas | `recetas` |
| Productores | `productores` |

### 5.4. Contenido inicial

Se crea la página **Quiénes somos**, donde se explica el objetivo de NovaHarvest.

También se publican tres entradas iniciales:

| Entrada | Categoría |
|---|---|
| Arranca la campaña de la cereza | Noticias |
| Mermelada de cereza para aprovechar la fruta madura | Recetas |
| Huerta Los Castaños: tres generaciones en Cabezuela | Productores |

### 5.5. Configuración de PHP

El archivo `wordpress/uploads.ini` establece los siguientes límites:

| Parámetro | Valor |
|---|---|
| `upload_max_filesize` | 25M |
| `post_max_size` | 30M |
| `memory_limit` | 256M |
| `max_execution_time` | 120 |

Además, se establece un máximo de cinco revisiones de las entradas mediante la configuración de WordPress en `compose.yaml`.

## 6. Uso de WP-CLI

WP-CLI permite administrar WordPress desde la terminal sin tener que realizar todas las operaciones desde el navegador.

El servicio se ejecuta bajo demanda mediante Docker Compose.

Para consultar la información de WP-CLI:

```bash
docker compose run --rm wpcli wp --info
```

Para comprobar si WordPress está instalado:

```bash
docker compose run --rm wpcli wp core is-installed
```

Para consultar las entradas:

```bash
docker compose run --rm wpcli wp post list
```

Para consultar las páginas:

```bash
docker compose run --rm wpcli wp post list --post_type=page
```

Para consultar las categorías:

```bash
docker compose run --rm wpcli wp term list category
```

El parámetro `--rm` elimina el contenedor temporal al terminar, sin eliminar los datos almacenados en los volúmenes.

## 7. Configuración de los archivos principales

| Archivo | Función |
|---|---|
| `compose.yaml` | Define los servicios, redes, variables y volúmenes |
| `.env.example` | Plantilla de las variables de entorno |
| `db/init/01-novaharvest.sql` | Inicializa la base de datos principal |
| `db/init/02-blog.sh` | Crea la base de datos y el usuario de WordPress |
| `nginx/conf.d/00-http.conf` | Redirige HTTP a HTTPS |
| `nginx/conf.d/novaharvest.conf` | Configuración HTTPS de la página principal |
| `nginx/conf.d/blog.conf` | Configuración HTTPS del diario |
| `scripts/generar-certificados.sh` | Genera los certificados HTTPS |
| `scripts/instalar-wordpress.sh` | Instala y configura WordPress |
| `wordpress/uploads.ini` | Configura los límites de PHP para WordPress |

## 8. Parar y reiniciar el proyecto

Para detener los contenedores sin eliminar los datos:

```bash
docker compose down
```

Para volver a arrancarlos:

```bash
docker compose up -d
```

Los datos se conservan porque están almacenados en los volúmenes de Docker.

### 8.1. Reiniciar completamente el proyecto

Si se quiere empezar desde cero, se pueden eliminar los contenedores y los volúmenes:

```bash
docker compose down -v
```

Después, para volver a construir y arrancar los servicios:

```bash
docker compose up -d --build --wait
```

Será necesario volver a ejecutar el instalador de WordPress:

```bash
./scripts/instalar-wordpress.sh
```

**Atención:** el comando `docker compose down -v` elimina los volúmenes y, por tanto, los datos almacenados en las bases de datos y en WordPress.

## 9. Seguridad

El proyecto incorpora diferentes medidas de seguridad:

- Las contraseñas se almacenan en `.env`, que no se sube al repositorio.
- Los certificados y las claves privadas no se incluyen en Git.
- PHP-FPM y MariaDB no publican sus puertos al exterior.
- Adminer solamente está disponible desde el propio equipo.
- La comunicación web utiliza HTTPS.
- Los datos se almacenan en volúmenes persistentes.
- Se limita el tamaño de las peticiones y las subidas de archivos.
- Se utiliza WP-CLI para automatizar la instalación y configuración del diario.

El certificado es autofirmado y está pensado para un entorno local de pruebas.

## 10. Estructura del proyecto

La estructura principal del proyecto es:

```text
NovaHarvest/
├── .env.example
├── .gitignore
├── README.md
├── compose.yaml
├── db/
│   └── init/
│       ├── 01-novaharvest.sql
│       └── 02-blog.sh
├── nginx/
│   ├── certs/
│   └── conf.d/
│       ├── 00-http.conf
│       ├── novaharvest.conf
│       └── blog.conf
├── php/
│   ├── Dockerfile
│   ├── php.ini
│   └── www.conf
├── scripts/
│   ├── generar-certificados.sh
│   └── instalar-wordpress.sh
├── web/
│   └── ...
└── wordpress/
    └── uploads.ini
```

Los archivos `.env` y los certificados de `nginx/certs/` se generan o configuran en el equipo local y no se suben al repositorio.

## 11. Control de versiones

El proyecto utiliza Git para guardar los cambios realizados durante el desarrollo.

Las fases de trabajo se guardan mediante commits diferenciados, siguiendo el formato establecido:

```text
UT2 Fase 1:
UT2 Fase 2:
UT2 Fase 3:
```

Para consultar el historial de cambios:

```bash
git log --oneline
```

Para comprobar el estado del repositorio:

```bash
git status
```

El archivo `.env` y los certificados deben permanecer fuera del repositorio.

---

**La huerta ya está en marcha.**
'''
