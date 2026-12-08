# Manual de usuario de Matika

## 1. Iniciar la aplicación

Abre Matika y pulsa **EMPEZAR**. La pantalla de acceso solicita correo y contraseña. La aplicación no muestra credenciales precargadas.

Para revisar el sistema sin crear una cuenta, usa el usuario estudiante de demostración:

| Correo | Contraseña |
|---|---|
| `miguel@gmail.com` | `12345678` |

También se puede crear una cuenta desde **Crear cuenta**. Ingresa nombre, correo, contraseña de al menos 8 caracteres y nivel de partida. El correo debe ser nuevo: para el usuario Miguel se debe usar **Iniciar sesión**, no volver a registrarlo.

## 2. Navegación principal

La barra inferior incluye:

- **Inicio:** saludo, racha, nivel, cuenta regresiva y acceso para empezar práctica o desafío.
- **Temas:** catálogo desde Aritmética básica hasta Cálculo integral. Selecciona un tema para iniciar una ronda relacionada.
- **Desafíos:** ofrece ejercicio aleatorio, nuevo desafío y examen final.
- **Perfil:** muestra el nombre y correo de la sesión, nivel, racha, XP y ejercicios resueltos; también permite cerrar sesión.
- **Botón `+`:** abre acciones rápidas para ejercicio aleatorio, descubrir temas, desafío o examen final.

El menú superior permite abrir el menú lateral, que también contiene Inicio, Temas, las opciones de práctica y Cerrar sesión. La app no tiene botón ni pestaña de notificaciones.

## 3. Resolver una ronda

1. En Inicio pulsa **Empezar sesión** o selecciona una modalidad en Desafíos.
2. Lee el ejercicio y elige una respuesta.
3. Pulsa **COMPROBAR** para ver si es correcta y recibir retroalimentación.
4. Pulsa **CONTINUAR** para ir al siguiente ejercicio.
5. Al terminar, revisa el resumen de aciertos y XP y vuelve al Inicio.

Las rondas del cliente presentan cinco preguntas, muestran tres vidas y actualizan el progreso visible durante la sesión. En caso de salir a mitad de una ronda, la app avisa que se perderá el progreso de esa ronda.

## 4. Ver el perfil y cerrar sesión

En **Perfil** puedes revisar la información de la cuenta autenticada y pulsar **CERRAR SESIÓN** para volver al acceso. Los indicadores de las rondas móviles de demostración se mantienen en el estado local de la aplicación; al cerrar la sesión se reinician.

## 5. Gestión de cuentas

- El registro crea la cuenta en el backend y acepta contraseñas de 8 a 100 caracteres.
- Un correo registrado no se puede volver a registrar; inicia sesión con esa cuenta.
- Si el acceso falla, verifica correo y contraseña y confirma que la API está disponible.
- Las cuentas de demostración son para revisión local. No uses sus contraseñas en un despliegue público.

## 6. Funciones del backend para revisión técnica

La interfaz móvil actual está orientada al estudiante. Para examinar datos persistentes y rutas administrativas:

1. Abre <http://localhost:8000/docs> después de iniciar el backend.
2. Usa `POST /api/v1/auth/login` con una de las cuentas de prueba.
3. Copia `access_token` de la respuesta y usa **Authorize** como `Bearer <token>` para las rutas protegidas.
4. Consulta los módulos, temas, progreso, repasos, logros y retos disponibles.
5. Inicia sesiones del backend y consulta su resultado persistido.
6. Para `GET /api/v1/admin/metricas` o crear contenido, inicia sesión con el usuario administrador:

| Correo | Contraseña | Permisos |
|---|---|---|
| `admin@matika.app` | `admin123` | Métricas y gestión administrativa del catálogo |

Los logs HTTP del backend aparecen en la consola del servicio y registran método, ruta, código de respuesta y duración, no contraseñas ni cuerpos de autenticación.

## 7. Diferencia entre la app móvil y las sesiones persistentes

El cliente Flutter autentica al usuario contra FastAPI, pero su catálogo visual y sus rondas de cinco ejercicios se alimentan actualmente de datos locales de demostración. Por ello, completar una ronda en Flutter actualiza los indicadores locales del perfil, no una fila de sesión en PostgreSQL.

El backend sí implementa sesiones persistentes, intentos, puntuación, XP, progreso por tema, logros y repasos. El [caso de estudio 2](casos-de-estudio.md) muestra cómo revisarlo desde Swagger.

## 8. Ayuda rápida

- **Error de contraseña mínima:** usa al menos 8 caracteres.
- **Correo o contraseña incorrectos:** asegúrate de usar la cuenta de estudiante o administrador apropiada y la base de datos local sembrada.
- **No se puede conectar:** sigue los pasos de verificación y solución de problemas del [manual de instalación](manual-instalacion.md).
