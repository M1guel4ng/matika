# Manual de instalación de Matika

## 1. Alcance

Matika incluye una aplicación Flutter para Android y una API REST FastAPI con PostgreSQL. La API administra cuentas, catálogo, sesiones de práctica, evaluación simbólica, gamificación y repasos. Las migraciones Alembic y los datos de demostración se aplican al iniciar el contenedor del backend.

> **Importante:** en la versión actual, el inicio de sesión y el registro de la app Flutter se comunican con la API. Las rondas de ejercicios del cliente Flutter usan datos de demostración locales; no se guardan como sesiones de PostgreSQL. El flujo persistente de sesiones está implementado en la API y se puede probar desde Swagger. Véase [Casos de estudio](casos-de-estudio.md).

## 2. Requisitos

### Para ejecutar la aplicación y la API

- Windows 10/11 de 64 bits.
- Git para obtener el código fuente.
- Docker Desktop con Docker Compose y contenedores Linux habilitados.
- Android Studio con Android SDK y un emulador Android, o un dispositivo Android con depuración USB.
- Flutter y Dart compatibles con el requisito del proyecto (`Dart SDK ^3.14.0`).
- Conexión a Internet durante la primera instalación de imágenes y dependencias.

### Herramientas opcionales

- DBeaver para inspeccionar PostgreSQL.
- VS Code o Android Studio para editar y ejecutar el código.
- Python 3.13 si se desea ejecutar el backend fuera de Docker.
- Los manuales se entregan en Markdown y pueden leerse en VS Code o GitHub; no requieren instalar librerías de documentación.

El contenedor instala PostgreSQL 16, Python 3.13 y las dependencias Python declaradas en [requirements.txt](../backend/requirements.txt). Las dependencias Flutter están declaradas en [pubspec.yaml](../pubspec.yaml).

### Software y librerías principales

| Componente | Tecnología |
|---|---|
| App móvil | Flutter / Dart |
| Interfaz y estado | `material_ui`, `flutter_riverpod` |
| Cliente HTTP móvil | `dio` |
| API | FastAPI y Uvicorn |
| Persistencia y migraciones | SQLAlchemy, Psycopg y Alembic |
| Base de datos | PostgreSQL 16 |
| Evaluación matemática | SymPy |
| Validación y seguridad | Pydantic Settings, PyJWT y bcrypt |
| Pruebas | Flutter Test y Pytest |

Las versiones de dependencias del backend se fijan en `backend/requirements.txt`; los rangos de Flutter se declaran en `pubspec.yaml` y se resuelven en `pubspec.lock`.

## 3. Instalar la base de datos y la API con Docker

Abre PowerShell en la raíz del repositorio:

```powershell
Copy-Item .env.example .env
docker compose up --build -d
```

El primer inicio descarga las imágenes, ejecuta las migraciones Alembic, carga el seed idempotente y levanta los servicios `db` y `backend`.

Comprueba los contenedores y la API:

```powershell
docker compose ps
Invoke-RestMethod http://localhost:8000/health
```

La comprobación de salud debe mostrar `status: ok`. Abre la documentación interactiva de la API en <http://localhost:8000/docs>.

Para observar el arranque y los logs de peticiones:

```powershell
docker compose logs -f backend
```

Pulsa `Ctrl+C` para dejar de seguir los logs; esto no detiene los contenedores.

## 4. Instalar y ejecutar la app Flutter

En otra ventana de PowerShell, desde la raíz del proyecto:

```powershell
flutter doctor -v
flutter pub get
flutter devices
flutter run
```

Selecciona un emulador o dispositivo Android disponible. El emulador Android accede al backend del host por `10.0.2.2:8000`; el cliente ya utiliza esa dirección por defecto. En Windows, Flutter puede mostrar una lista de dispositivos y pedir que se elija uno.

Para utilizar un teléfono físico, conecta el teléfono y configura la dirección IP del equipo que ejecuta Docker, accesible desde la red local:

```powershell
flutter run --dart-define=API_BASE_URL=http://192.168.1.20:8000/api/v1
```

Reemplaza `192.168.1.20` por la IP real del equipo. El firewall de Windows debe permitir esa conexión. No uses `10.0.2.2` desde un teléfono físico.

## 5. Cuentas de demostración

El comando de inicio del contenedor ejecuta `python -m app.db.seed`. El seed crea los siguientes usuarios y datos iniciales:

| Rol | Correo | Contraseña | Uso |
|---|---|---|---|
| Estudiante | `miguel@gmail.com` | `12345678` | Cuenta de demostración solicitada; nivel básico |
| Estudiante | `livia@matika.app` | `matika123` | Datos iniciales de ejemplo del sistema |
| Administrador | `admin@matika.app` | `admin123` | Probar rutas administrativas de la API |

Estas son credenciales públicas de desarrollo, no cuentas seguras para producción. No se muestran como valores precargados en la interfaz. El registro requiere un correo válido y una contraseña de al menos 8 caracteres.

## 6. Inspección de PostgreSQL

Conecta DBeaver a la base del contenedor:

| Campo | Valor predeterminado |
|---|---|
| Host | `localhost` |
| Puerto | `5432` |
| Base de datos | `matika_db` |
| Usuario | `matika_user` |
| Contraseña | `matika_dev_password` |

El esquema de referencia está en [01_mvp_schema.sql](../backend/sql/01_mvp_schema.sql); la estructura oficial se aplica con las migraciones en `backend/alembic/versions/`. Los datos de arranque se definen en [seed.py](../backend/app/db/seed.py). PostgreSQL conserva los datos en el volumen Docker `matika_pgdata` al detener o actualizar los contenedores.

## 7. Ejecución local opcional del backend

Usa esta alternativa si quieres ejecutar FastAPI directamente en Windows y mantener PostgreSQL en Docker.

1. Levanta solo PostgreSQL desde la raíz:

   ```powershell
   docker compose up -d db
   ```

2. En `backend/`, crea el entorno local y configura el archivo de variables. La plantilla usa `localhost:5432`, apropiado para esta modalidad:

   ```powershell
   Set-Location backend
   Copy-Item .env.example .env
   py -3.13 -m venv .venv
   .\.venv\Scripts\python.exe -m pip install -r requirements.txt
   ```

3. Aplica migraciones, carga el seed y ejecuta la API:

   ```powershell
   .\.venv\Scripts\alembic.exe upgrade head
   .\.venv\Scripts\python.exe -m app.db.seed
   .\.venv\Scripts\python.exe -m uvicorn app.main:app --reload --host 0.0.0.0 --port 8000
   ```

No ejecutes al mismo tiempo el servicio `backend` de Docker y Uvicorn local, porque ambos usan el puerto 8000. Si modificas `.env`, conserva `localhost` para la ejecución local y `db` para la conexión entre contenedores.

## 8. Ejecutar pruebas

Desde la raíz, con la pila de Docker iniciada:

```powershell
Set-Location backend
.\.venv\Scripts\python.exe -m pytest -v
Set-Location ..
flutter test
flutter analyze
```

Las pruebas Python usan una base SQLite temporal y no modifican la base persistente de demostración.

## 9. Detener y preservar los datos

Para detener los servicios y conservar la base:

```powershell
docker compose down
```

Para volver a iniciar después:

```powershell
docker compose up -d
```

> **Advertencia:** `docker compose down -v` elimina también el volumen `matika_pgdata` y todos los datos guardados. Úsalo solo si quieres borrar y reconstruir la base desde cero.

## 10. Solución de problemas

- **El puerto 8000 ya está ocupado:** detén el backend local o cambia `APP_PORT` en `.env`; vuelve a iniciar Docker con `docker compose up -d`.
- **El puerto 5432 ya está ocupado:** cambia `POSTGRES_PORT` en `.env` y ajusta la URL usada por un backend local.
- **La app no conecta en el emulador:** confirma que `docker compose ps` muestre el backend activo y que `http://localhost:8000/health` responda. En el emulador usa la dirección predeterminada `10.0.2.2`.
- **La app no conecta desde el teléfono:** usa `API_BASE_URL` con la IP del equipo y permite el puerto 8000 en el firewall.
- **Las credenciales no funcionan:** confirma que el backend correcto está activo y ejecuta desde la raíz `docker compose logs backend`. El contenedor siembra la base durante el arranque; para volver a ejecutar el seed sin reiniciar:

  ```powershell
  docker exec matika_backend python -m app.db.seed
  ```
