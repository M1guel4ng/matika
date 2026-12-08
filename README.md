# Matika

Matika es una aplicación educativa de matemáticas con cliente móvil Flutter y API REST FastAPI respaldada por PostgreSQL. Este repositorio incluye datos de demostración, migraciones de base de datos y pruebas automatizadas.

## Documentación

- [Manual de instalación](docs/manual-instalacion.md): requisitos, puesta en marcha con Docker, ejecución de Flutter, base de datos y pruebas.
- [Manual de usuario](docs/manual-usuario.md): acceso, registro, navegación y uso de las funciones disponibles.
- [Casos de estudio y guiones de tutorial](docs/casos-de-estudio.md): dos escenarios reproducibles con baterías de datos y criterios de aceptación.
- [Documentación del backend](backend/README.md): API, estructura y ejecución local.

## Inicio rápido en Windows

Con Docker Desktop y Flutter instalados, desde la raíz del proyecto:

```powershell
Copy-Item .env.example .env
docker compose up --build -d
flutter pub get
flutter run
```

La API queda disponible en `http://localhost:8000` y la documentación interactiva en `http://localhost:8000/docs`. Consulta el [manual de instalación](docs/manual-instalacion.md) antes de usar datos persistentes o desplegar el sistema.

## Credenciales de demostración

| Rol | Correo | Contraseña |
|---|---|---|
| Estudiante | `miguel@gmail.com` | `12345678` |
| Estudiante | `livia@matika.app` | `matika123` |
| Administrador de la API | `admin@matika.app` | `admin123` |

Son cuentas locales de demostración creadas por el seed; no se deben utilizar en producción.
