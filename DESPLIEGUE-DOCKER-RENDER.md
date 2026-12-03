# Despliegue con Docker y Render

Este documento describe cómo validar la aplicación en Docker y luego publicarla en
Render. **A la fecha de este documento esos dos despliegues todavía no se han
ejecutado**: la evidencia del proyecto corresponde a la ejecución local con el JAR
(7/7 pruebas JUnit y 26/26 verificaciones HTTP). No se debe afirmar lo contrario en
el informe hasta completar los pasos y guardar la evidencia real.

---

## 0. Requisitos

| Herramienta | Verificación |
|---|---|
| Windows 11 con virtualización habilitada | `systeminfo` |
| WSL2 | `wsl --status` |
| Docker Desktop | `docker --version` |
| Docker Compose v2 | `docker compose version` |
| Git con acceso al repositorio | `git remote -v` |
| Cuenta en Render y repositorio en GitHub | Panel de Render |

Si Docker no está instalado:

```powershell
winget install -e --id Docker.DockerDesktop
```

Reinicia Windows, abre Docker Desktop y espera a que el motor indique **Running**.
En **Settings > Resources > WSL Integration** habilita la distribución que uses.

Comprobación final:

```powershell
docker run --rm hello-world
```

---

## 1. Preparar variables locales

En la raíz del proyecto (`sistema muebleria ofimarck`):

```powershell
Copy-Item .env.example .env
notepad .env
```

Define una clave real en `DB_PASSWORD`. El archivo `.env` está ignorado por Git y
excluido del contexto de Docker.

Si tienes la aplicación local ocupando el puerto 8080, deténla antes de levantar
los contenedores:

```powershell
Get-NetTCPConnection -LocalPort 8080 -State Listen |
    Select-Object OwningProcess
Stop-Process -Id <PID>
```

---

## 2. Validar Docker localmente

```powershell
cd "C:\Users\sammmmmmmmmm\Desktop\PROYECTO MUEBLES OFIMARCK - copia\sistema muebleria ofimarck"

docker compose config
docker compose build --no-cache
docker compose up -d
docker compose ps
```

`docker compose ps` debe mostrar `ofimarck-db` como `healthy` y `ofimarck-app` como
`running`/`healthy`. Sigue el arranque:

```powershell
docker compose logs -f app
```

Espera la línea de Tomcat iniciado en el puerto 8080 y verifica la salud:

```powershell
Invoke-RestMethod http://localhost:8080/actuator/health
```

Respuesta esperada:

```text
status
------
UP
```

Comprobaciones adicionales:

```powershell
# La imagen corre con usuario no root
docker compose exec app id

# Flyway aplicó las tres migraciones
docker compose exec app sh -c "ls -la /app"

# La base responde
docker compose exec db pg_isready -U ofimarck -d muebles_ofimarck
```

Prueba de humo en el navegador:

1. Abre `http://localhost:8080`.
2. Inicia sesión con `admin@ofimarck.pe` / `admin123`.
3. Entra a `/catalogo`, agrega un producto al carrito y revisa `/admin`.
4. Cierra sesión y vuelve a entrar (valida cookies y sesión).

Para detener sin borrar datos:

```powershell
docker compose down
```

Para reiniciar desde cero (borra la base del contenedor):

```powershell
docker compose down -v
```

### Qué valida esta etapa

- La imagen multi-etapa compila con Java 17.
- El contenedor arranca sin credenciales dentro de la imagen.
- Flyway crea el esquema `muebleria` y aplica `V1`, `V2` y `V3`.
- La aplicación responde en `/actuator/health` y el login funciona.

**Guarda evidencia**: captura de `docker compose ps`, salida de `docker compose logs`,
respuesta del health check y una captura del login. Esa evidencia es la que podrá
incorporarse al Capítulo 4.

---

## 3. Publicar el código en GitHub

Render construye desde el repositorio, no desde tu disco. En el estado actual hay
archivos sin versionar que son imprescindibles: `Dockerfile`, `docker-compose.yml`,
`render.yaml`, `.dockerignore`, `src/main/resources/static/css`, `static/js`,
`static/img/sofa-seccional.jpg` y `scripts/`.

```powershell
git status
git add .
git commit -m "Preparar despliegue con Docker y Render"
git push origin main
```

Antes del push confirma que **no** se suben credenciales:

```powershell
git status --short
git ls-files | Select-String "application.properties$|^\.env$"
```

`src/main/resources/application.properties` y `.env` no deben aparecer. Sí deben
aparecer `application-production.properties`, `Dockerfile` y `render.yaml`.

---

## 4. Crear los servicios en Render

### Opción A: Blueprint (recomendada si el repositorio está listo)

1. Render Dashboard > **New +** > **Blueprint**.
2. Selecciona el repositorio `proyecto-muebleria-ofimarck` y la rama `main`.
3. Render lee `render.yaml` y muestra:
   - `ofimarck-web` (Web Service, Docker, plan free).
   - `ofimarck-db` (PostgreSQL, base `muebles_ofimarck`, usuario `ofimarck`).
4. Completa `MAIL_HOST`, `MAIL_USER` y `MAIL_PASSWORD` si vas a enviar correos; si
   no, déjalas vacías.
5. **Apply**.

El Blueprint inyecta `DB_HOST`, `DB_PORT`, `DB_NAME`,
`SPRING_DATASOURCE_USERNAME` y `SPRING_DATASOURCE_PASSWORD` desde la base. No hace
falta pegar la URL JDBC a mano.

### Opción B: manual

1. **New +** > **PostgreSQL**:
   - Name: `ofimarck-db`
   - Database: `muebles_ofimarck`
   - User: `ofimarck`
   - Plan: free
2. Cuando esté disponible, copia **Internal Host**, puerto, usuario y contraseña.
3. **New +** > **Web Service** > conecta el repositorio.
   - Runtime: **Docker**
   - Dockerfile Path: `./Dockerfile`
   - Health Check Path: `/actuator/health`
   - Plan: free
4. Variables de entorno:

| Variable | Valor |
|---|---|
| `SPRING_PROFILES_ACTIVE` | `production` |
| `DB_HOST` | Host interno de la base |
| `DB_PORT` | `5432` |
| `DB_NAME` | `muebles_ofimarck` |
| `SPRING_DATASOURCE_USERNAME` | `ofimarck` |
| `SPRING_DATASOURCE_PASSWORD` | Contraseña de la base |
| `MAIL_HOST` | Opcional |
| `MAIL_USER` | Opcional |
| `MAIL_PASSWORD` | Opcional |

No uses `localhost` ni el host externo: dentro de Render el servicio se conecta por
la red privada con el **Internal Host**.

---

## 5. Verificar el despliegue

Cuando el servicio muestre **Live**:

```powershell
Invoke-RestMethod https://<servicio>.onrender.com/actuator/health
```

Debe devolver `UP`. Luego:

1. Abre `https://<servicio>.onrender.com`.
2. Inicia sesión con `admin@ofimarck.pe` / `admin123`.
3. Recorre `/catalogo`, `/carrito` y `/admin`.
4. Revisa **Logs** en Render: deben aparecer las migraciones de Flyway y el arranque
   de Tomcat sin excepciones.

Guarda capturas de la URL pública, del health check y del login. Con esas capturas
sí se puede actualizar el Capítulo 4 y el Anexo G indicando "despliegue en Render"
con fecha y URL.

---

## 6. Diagnóstico rápido

| Síntoma | Causa probable | Solución |
|---|---|---|
| `Connection refused` a la base | Se usó `localhost` o el host externo | Usa `DB_HOST` interno de Render |
| `FATAL: database ... does not exist` | `DB_NAME` incorrecto | Debe ser `muebles_ofimarck` |
| `schema "muebleria" does not exist` | Flyway no ejecutó | Revisa logs; confirma `SPRING_PROFILES_ACTIVE=production` |
| Health check en `STARTING` por mucho tiempo | Arranque en frío del plan free | Espera; el servicio se suspende tras 15 min de inactividad |
| `DOWN` por correo | Variables `MAIL_*` inválidas | Déjalas vacías; el health de correo está desactivado |
| Error de `SPRING_DATASOURCE_URL` | Se pegó `postgresql://` | Usa `DB_HOST`/`DB_PORT`/`DB_NAME` como en este documento |
| La página carga sin estilos | `static/css` o `static/js` no se versionaron | Confirma que están en Git y vuelve a desplegar |

### Límites del plan gratuito

- El Web Service se suspende tras un periodo de inactividad y tarda en despertar.
- La base PostgreSQL gratuita tiene límite de vigencia y almacenamiento; Render puede
  eliminarla si no se migra a un plan pagado.
- Para la entrega académica es suficiente, pero no debe presentarse como un entorno
  de producción permanente.

---

## 7. Actualización del informe

Solo después de ejecutar los pasos anteriores:

1. Agrega en el Capítulo 4 la subsección "Validación con Docker" con las capturas de
   `docker compose ps`, health check y login.
2. Agrega "Despliegue en Render" con la URL pública, fecha, plan y capturas.
3. Actualiza el Anexo G con los comandos realmente ejecutados y sus salidas.
4. Si algún paso falla, registra el error y la corrección; no describas como exitoso
   un despliegue que no se completó.
