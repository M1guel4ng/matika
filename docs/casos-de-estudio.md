# Casos de estudio implementados en Matika

Los siguientes casos usan funcionalidades y datos presentes en el repositorio. La app Flutter y el backend se distinguen explícitamente: las rondas de cinco preguntas del cliente son de demostración local, mientras que las sesiones creadas por la API quedan persistidas en PostgreSQL.

## Caso de estudio 1 — Práctica guiada de matemáticas en la app móvil

### Objetivo

Comprobar el flujo de un estudiante que inicia sesión, resuelve una ronda de cinco preguntas de distintos niveles y revisa el resultado en el perfil.

### Usuario y entorno

- Rol: estudiante.
- Cuenta de demostración: `miguel@gmail.com`.
- Contraseña: `12345678`.
- Requisito: app Flutter ejecutándose y API disponible para autenticar.

### Batería de datos

La batería corresponde a [`MockMatikaData.coreFiveExercises`](../lib/data/mock_matika_data.dart) y tiene respuestas verificables incluidas en el cliente:

| N.º | Tema | Ejercicio | Respuesta correcta | XP del ejercicio |
|---:|---|---|---|---:|
| 1 | Álgebra | Resolver `4 + 4x = 12` | `2` | 20 |
| 2 | Aritmética | Calcular `25% de 80 + 3²` | `29` | 20 |
| 3 | Trigonometría | Calcular `sen(30°) + cos(60°)` | `1` | 20 |
| 4 | Cálculo diferencial | Evaluar `lim (x² - 5x + 6)/(x - 2)` cuando `x → 2` | `-1` | 20 |
| 5 | Cálculo integral | Integrar `5x⁴ - 6x² + 3` | `x⁵ - 2x³ + 3x + c` | 30 |

Con las cinco respuestas correctas, el resumen de esta ronda debe indicar **5 de 5** y **110 XP** ganados. Los cuatro primeros ejercicios dan 20 XP cada uno y el ejercicio integral da 30 XP.

### Procedimiento

1. Abre Matika, pulsa **EMPEZAR** e inicia sesión con la cuenta de Miguel.
2. Desde Inicio, pulsa **Empezar sesión** para iniciar la ronda principal de cinco ejercicios.
3. En cada pregunta, selecciona la opción correcta según la batería de datos y pulsa **COMPROBAR**.
4. Revisa la explicación y pulsa **CONTINUAR** hasta completar las cinco.
5. Verifica el resumen final: cinco respuestas correctas y 110 XP.
6. Regresa al Inicio y abre **Perfil** para confirmar que el estado local refleja la práctica.

### Criterios de aceptación

- El usuario puede iniciar sesión con la cuenta de demostración.
- Cada respuesta correcta activa la retroalimentación positiva y suma los XP indicados.
- La ronda termina después de cinco ejercicios y presenta su resumen.
- Los indicadores visibles de la app reflejan el resultado durante esa ejecución.

### Alcance del resultado

Esta ronda se sirve de datos locales Flutter y no se guarda como sesión en PostgreSQL. La integración de las sesiones móviles con los endpoints persistentes no forma parte del flujo actual.

### Guion sugerido para el video tutorial

Duración sugerida: **6–8 minutos**, menor al máximo de 15 minutos.

1. Presentar Matika y el objetivo de la práctica (0:00–0:45).
2. Mostrar acceso con el usuario de demostración (0:45–1:30).
3. Recorrer la ronda, responder las cinco preguntas y mostrar retroalimentación (1:30–5:30).
4. Revisar el resumen de 5/5, XP y Perfil (5:30–7:00).
5. Aclarar brevemente que esta ronda de demostración conserva el estado local de la app (7:00–7:30).

## Caso de estudio 2 — Sesión persistente de aritmética en el backend

### Objetivo

Validar que un estudiante puede iniciar una sesión del backend, responder ejercicios almacenados en PostgreSQL y obtener resultados, XP, progreso y repaso programado.

### Usuario y entorno

- Rol: estudiante.
- Cuenta de demostración: `miguel@gmail.com`.
- Contraseña: `12345678`.
- Herramienta: Swagger en <http://localhost:8000/docs>.
- Requisito: Docker Compose activo y seed ejecutado.

### Batería de datos

El seed incluye dos ejercicios de Aritmética básica:

| N.º | Tipo | Enunciado | Respuesta que se enviará |
|---:|---|---|---|
| 1 | Numérico | `25% de 80 + 3²` | `29` |
| 2 | CPA visual | Cuadrícula de 3 filas por 4 bloques | `12` |

El backend valida la respuesta numérica con tolerancia `0.001`; la respuesta CPA debe equivaler a `12`.

### Procedimiento en Swagger

1. Abre `/docs` y ejecuta `POST /api/v1/auth/login` con:

   ```json
   {
     "correo": "miguel@gmail.com",
     "password": "12345678"
   }
   ```

2. Copia el `access_token` de la respuesta y pulsa **Authorize**. En el campo Bearer introduce el token de acceso.
3. Ejecuta `GET /api/v1/temas`. Busca el tema **Aritmética básica** y anota su `id`.
4. Ejecuta `POST /api/v1/sesiones` con ese ID:

   ```json
   {
     "tema_id": 1,
     "tipo_sesion": "practica",
     "limite_ejercicios": 5
   }
   ```

   Sustituye `1` por el ID real de Aritmética básica. La respuesta incluye el ID de sesión y los IDs de los dos ejercicios.

5. Para cada ejercicio recibido, ejecuta `POST /api/v1/sesiones/{sesion_id}/intentos`, usando el ID real de ejercicio y la respuesta correspondiente:

   ```json
   {
     "ejercicio_id": 1,
     "respuesta_enviada": "29"
   }
   ```

   Para el ejercicio CPA, cambia el ID y `respuesta_enviada` a `"12"`. No envíes `opcion_id`: estos dos ejercicios no son de selección múltiple.

6. Ejecuta `POST /api/v1/sesiones/{sesion_id}/finalizar`.
7. Revisa el resumen de la sesión y ejecuta `GET /api/v1/repasos/pendientes` con el mismo token.

### Resultados esperados

- La sesión se completa con **2 de 2 aciertos** y **100 %**.
- La respuesta de finalización contiene XP, racha y fecha del siguiente repaso.
- El repaso del tema queda pendiente y aparece en `GET /api/v1/repasos/pendientes`.
- El backend crea/actualiza progreso por tema y evalúa logros y retos.

### Criterios de aceptación

- Las rutas protegidas requieren un token válido.
- El evaluador acepta `29` para el ejercicio numérico y `12` para CPA.
- La sesión queda completada y sus intentos se asocian al usuario autenticado.
- La respuesta final expone puntuación y próximo repaso.

### Evidencia en el repositorio

- `backend/tests/test_api_flow.py`: sesión de aritmética, intentos, finalización, gamificación y repaso.
- `backend/app/db/seed.py`: batería de ejercicios y catálogo precargados.
- `backend/app/api/v1/routes/sessions.py`: endpoints de sesiones e intentos.

### Guion sugerido para el video tutorial

Duración sugerida: **8–10 minutos**, menor al máximo de 15 minutos.

1. Abrir Swagger y explicar las rutas utilizadas (0:00–1:00).
2. Autenticarse como estudiante y autorizar las peticiones (1:00–2:30).
3. Consultar temas y obtener el ID de Aritmética básica (2:30–3:30).
4. Crear la sesión y responder los ejercicios con `29` y `12` (3:30–6:30).
5. Finalizar, revisar porcentaje/XP y consultar repasos pendientes (6:30–8:30).
6. Resumir qué información persiste en la base de datos (8:30–9:00).

## Otras funciones implementadas relacionadas

Además de los dos casos de estudio, el backend permite que el administrador cree ejercicios y calcule métricas. Para comprobarlo, inicia sesión con `admin@matika.app` / `admin123`, abre `GET /api/v1/admin/metricas` y `POST /api/v1/ejercicios` en Swagger. El test `test_admin_metrics_and_create_exercise` contiene un ejemplo de payload para crear un ejercicio algebraico en Álgebra. El motor SymPy también comprueba equivalencias algebraicas e integrales; sus casos están en `backend/tests/test_sympy_evaluator.py`.

## Reproducir la batería automatizada

Desde PowerShell, en la raíz del repositorio:

```powershell
Set-Location backend
.\.venv\Scripts\python.exe -m pytest -v
Set-Location ..
flutter test
flutter analyze
```

Las pruebas de backend crean una base SQLite temporal; no borran ni alteran la base PostgreSQL persistente.
