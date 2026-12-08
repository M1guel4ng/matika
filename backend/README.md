# Matika Backend (FastAPI + SymPy + PostgreSQL + Alembic)

Backend REST modular de **Matika**, encargado de autenticación JWT, catálogo de módulos/temas, despacho de ejercicios multimodales, evaluación simbólica con **SymPy**, algoritmo de **repetición espaciada**, sistema de **gamificación** y métricas administrativas.

## Estructura

```text
backend/
├── alembic/                  # Migraciones de PostgreSQL (001 inicial, 002 auth)
├── app/
│   ├── api/v1/routes/        # Endpoints REST (auth, catalog, sessions, progress, math, admin)
│   ├── core/                 # Configuración (.env), conexión SQLAlchemy y seguridad JWT
│   ├── db/seed.py            # Carga inicial idempotente de usuarios, temas, ejercicios y retos
│   ├── models/               # Modelos ORM SQLAlchemy para las 15 tablas
│   ├── schemas/              # Esquemas Pydantic v2 de entrada/salida
│   ├── services/             # Motor SymPy, repetición espaciada y gamificación
│   └── main.py               # Aplicación FastAPI + Swagger UI (/docs)
├── sql/01_mvp_schema.sql     # DDL PostgreSQL de referencia para DBeaver
├── tests/                    # Pruebas automatizadas con Pytest
├── Dockerfile
└── requirements.txt
```

## Puesta en marcha con Docker Compose (recomendado)

Desde la raíz del proyecto (`matika/`):

1. Copia el archivo de entorno:
   ```powershell
   copy .env.example .env
   ```
2. Levanta PostgreSQL y FastAPI:
   ```powershell
   docker compose up --build
   ```
3. Verifica en el navegador:
   - Salud del servicio: `http://localhost:8000/health`
   - Documentación interactiva Swagger UI: `http://localhost:8000/docs`
   - Base de datos en **DBeaver**: Host `localhost`, Puerto `5432`, Base `matika_db`, Usuario `matika_user`, Contraseña `matika_dev_password`.

## Ejecución local sin Docker (desarrollo y pruebas)

```powershell
cd backend
.\.venv\Scripts\python.exe -m pytest -v
```

Para correr contra PostgreSQL local con Alembic:
```powershell
alembic upgrade head
python -m app.db.seed
uvicorn app.main:app --reload --port 8000
```

## Credenciales Seed de Prueba

- **Estudiante**: `livia@matika.app` / `matika123`
- **Administrador**: `admin@matika.app` / `admin123`
