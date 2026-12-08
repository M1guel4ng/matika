-- =============================================================================
-- BASE DE DATOS INICIAL (MVP) - SISTEMA MATIKA (PostgreSQL)
-- Diseñada para iniciar el desarrollo y evolucionar con migraciones (Alembic)
-- =============================================================================

BEGIN;

-- -----------------------------------------------------------------------------
-- 1. USUARIOS Y PROGRESIÓN BASE
-- -----------------------------------------------------------------------------

CREATE TABLE usuarios (
    id                      BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    nombre                  VARCHAR(120) NOT NULL,
    correo                  VARCHAR(180) UNIQUE,
    rol                     VARCHAR(20) NOT NULL DEFAULT 'estudiante'
                            CHECK (rol IN ('estudiante', 'administrador')),
    nivel_partida           VARCHAR(20)
                            CHECK (nivel_partida IN ('basico', 'intermedio', 'universitario')),
    xp_total                INTEGER NOT NULL DEFAULT 0 CHECK (xp_total >= 0),
    nivel_actual            INTEGER NOT NULL DEFAULT 1 CHECK (nivel_actual >= 1),
    racha_actual            INTEGER NOT NULL DEFAULT 0 CHECK (racha_actual >= 0),
    mejor_racha             INTEGER NOT NULL DEFAULT 0 CHECK (mejor_racha >= racha_actual),
    ultima_fecha_actividad  DATE,
    activo                  BOOLEAN NOT NULL DEFAULT TRUE,
    creado_en               TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- -----------------------------------------------------------------------------
-- 2. CATÁLOGO DE CONTENIDOS MATEMÁTICOS
-- -----------------------------------------------------------------------------

CREATE TABLE modulos (
    id               BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    titulo           VARCHAR(150) NOT NULL UNIQUE,
    descripcion      TEXT NOT NULL,
    nivel_categoria  VARCHAR(20) NOT NULL
                     CHECK (nivel_categoria IN ('basico', 'intermedio', 'universitario')),
    orden            INTEGER NOT NULL CHECK (orden >= 1),
    activo           BOOLEAN NOT NULL DEFAULT TRUE,
    creado_en        TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE temas (
    id                   BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    modulo_id            BIGINT NOT NULL REFERENCES modulos(id) ON DELETE RESTRICT,
    prerrequisito_id     BIGINT REFERENCES temas(id) ON DELETE SET NULL,
    titulo               VARCHAR(180) NOT NULL,
    descripcion          TEXT,
    explicacion_teorica  TEXT,
    dificultad           VARCHAR(20) NOT NULL DEFAULT 'basica'
                         CHECK (dificultad IN ('basica', 'media', 'avanzada')),
    orden                INTEGER NOT NULL CHECK (orden >= 1),
    umbral_dominio       NUMERIC(5,2) NOT NULL DEFAULT 80.00
                         CHECK (umbral_dominio > 0 AND umbral_dominio <= 100),
    activo               BOOLEAN NOT NULL DEFAULT TRUE,
    creado_en            TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    CONSTRAINT uq_tema_modulo_titulo UNIQUE (modulo_id, titulo),
    CONSTRAINT chk_no_autoprerrequisito CHECK (prerrequisito_id IS NULL OR prerrequisito_id <> id)
);

-- -----------------------------------------------------------------------------
-- 3. BANCO DE EJERCICIOS MULTIMODALES (SymPy, CPA y Guiados vía JSONB)
-- -----------------------------------------------------------------------------

CREATE TABLE ejercicios (
    id                  BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    tema_id             BIGINT NOT NULL REFERENCES temas(id) ON DELETE RESTRICT,
    tipo_ejercicio      VARCHAR(30) NOT NULL
                        CHECK (tipo_ejercicio IN (
                            'seleccion_multiple', 'numerico', 'algebraico',
                            'cpa_visual', 'guiado_pasos'
                        )),
    enunciado           TEXT NOT NULL,
    dificultad          VARCHAR(20) NOT NULL DEFAULT 'basica'
                        CHECK (dificultad IN ('basica', 'media', 'avanzada')),
    respuesta_esperada  TEXT NOT NULL,
    configuracion_json  JSONB NOT NULL DEFAULT '{}'::jsonb,
    retroalimentacion   TEXT NOT NULL,
    activo              BOOLEAN NOT NULL DEFAULT TRUE,
    creado_en           TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE ejercicio_opciones (
    id                           BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    ejercicio_id                 BIGINT NOT NULL REFERENCES ejercicios(id) ON DELETE CASCADE,
    texto_opcion                 TEXT NOT NULL,
    es_correcta                  BOOLEAN NOT NULL DEFAULT FALSE,
    retroalimentacion_distractor TEXT,
    orden                        INTEGER NOT NULL DEFAULT 1 CHECK (orden >= 1)
);

CREATE UNIQUE INDEX uq_una_opcion_correcta
    ON ejercicio_opciones (ejercicio_id)
    WHERE es_correcta = TRUE;

-- -----------------------------------------------------------------------------
-- 4. SESIONES DE PRÁCTICA E INTENTOS (RECUPERACIÓN ACTIVA)
-- -----------------------------------------------------------------------------

CREATE TABLE sesiones (
    id                   BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    usuario_id           BIGINT NOT NULL REFERENCES usuarios(id) ON DELETE CASCADE,
    tema_id              BIGINT REFERENCES temas(id) ON DELETE RESTRICT,
    tipo_sesion          VARCHAR(25) NOT NULL
                         CHECK (tipo_sesion IN ('practica', 'repaso', 'repaso_entrelazado', 'desafio')),
    estado               VARCHAR(20) NOT NULL DEFAULT 'en_progreso'
                         CHECK (estado IN ('en_progreso', 'completada', 'abandonada')),
    total_ejercicios     INTEGER NOT NULL DEFAULT 0 CHECK (total_ejercicios >= 0),
    total_aciertos       INTEGER NOT NULL DEFAULT 0 CHECK (total_aciertos >= 0),
    porcentaje_aciertos  NUMERIC(5,2) NOT NULL DEFAULT 0.00
                         CHECK (porcentaje_aciertos >= 0 AND porcentaje_aciertos <= 100),
    xp_otorgado          INTEGER NOT NULL DEFAULT 0 CHECK (xp_otorgado >= 0),
    iniciada_en          TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    finalizada_en        TIMESTAMPTZ,
    CONSTRAINT chk_aciertos_validos CHECK (total_aciertos <= total_ejercicios)
);

CREATE TABLE intentos_ejercicios (
    id                 BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    sesion_id          BIGINT NOT NULL REFERENCES sesiones(id) ON DELETE CASCADE,
    usuario_id         BIGINT NOT NULL REFERENCES usuarios(id) ON DELETE CASCADE,
    ejercicio_id       BIGINT NOT NULL REFERENCES ejercicios(id) ON DELETE RESTRICT,
    tema_id            BIGINT NOT NULL REFERENCES temas(id) ON DELETE RESTRICT,
    opcion_id          BIGINT REFERENCES ejercicio_opciones(id) ON DELETE SET NULL,
    respuesta_enviada  TEXT NOT NULL,
    es_correcto        BOOLEAN NOT NULL,
    realizado_en       TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    CONSTRAINT uq_intento_sesion_ejercicio UNIQUE (sesion_id, ejercicio_id)
);

-- -----------------------------------------------------------------------------
-- 5. SEGUIMIENTO, REPETICIÓN ESPACIADA Y HORARIOS
-- -----------------------------------------------------------------------------

CREATE TABLE progreso_temas (
    id                    BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    usuario_id            BIGINT NOT NULL REFERENCES usuarios(id) ON DELETE CASCADE,
    tema_id               BIGINT NOT NULL REFERENCES temas(id) ON DELETE RESTRICT,
    estado                VARCHAR(20) NOT NULL DEFAULT 'bloqueado'
                          CHECK (estado IN ('bloqueado', 'disponible', 'en_progreso', 'dominado')),
    total_intentos        INTEGER NOT NULL DEFAULT 0 CHECK (total_intentos >= 0),
    total_aciertos        INTEGER NOT NULL DEFAULT 0 CHECK (total_aciertos >= 0),
    porcentaje_aciertos   NUMERIC(5,2) NOT NULL DEFAULT 0.00
                          CHECK (porcentaje_aciertos >= 0 AND porcentaje_aciertos <= 100),
    sesiones_completadas  INTEGER NOT NULL DEFAULT 0 CHECK (sesiones_completadas >= 0),
    ultima_practica_en    TIMESTAMPTZ,
    CONSTRAINT uq_progreso_usuario_tema UNIQUE (usuario_id, tema_id),
    CONSTRAINT chk_progreso_aciertos CHECK (total_aciertos <= total_intentos)
);

CREATE TABLE repasos_programados (
    id                         BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    usuario_id                 BIGINT NOT NULL REFERENCES usuarios(id) ON DELETE CASCADE,
    tema_id                    BIGINT NOT NULL REFERENCES temas(id) ON DELETE RESTRICT,
    estado                     VARCHAR(20) NOT NULL DEFAULT 'pendiente'
                               CHECK (estado IN ('pendiente', 'completado', 'reprogramado')),
    intervalo_dias             INTEGER NOT NULL CHECK (intervalo_dias >= 1),
    repeticiones_consecutivas  INTEGER NOT NULL DEFAULT 0 CHECK (repeticiones_consecutivas >= 0),
    ultimo_porcentaje          NUMERIC(5,2) CHECK (ultimo_porcentaje >= 0 AND ultimo_porcentaje <= 100),
    fecha_programada           TIMESTAMPTZ NOT NULL,
    completado_en              TIMESTAMPTZ,
    creado_en                  TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE UNIQUE INDEX uq_repaso_pendiente_por_tema
    ON repasos_programados (usuario_id, tema_id)
    WHERE estado = 'pendiente';

CREATE TABLE horarios_estudio (
    id                     BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    usuario_id             BIGINT NOT NULL UNIQUE REFERENCES usuarios(id) ON DELETE CASCADE,
    dias_semana            SMALLINT[] NOT NULL,
    hora_preferida         TIME NOT NULL,
    recordatorios_activos  BOOLEAN NOT NULL DEFAULT TRUE,
    CONSTRAINT chk_dias_validos CHECK (
        cardinality(dias_semana) >= 1
        AND dias_semana <@ ARRAY[1,2,3,4,5,6,7]::SMALLINT[]
    )
);

-- -----------------------------------------------------------------------------
-- 6. GAMIFICACIÓN (LOGROS, OBJETIVOS, MISIONES Y DESAFÍOS)
-- -----------------------------------------------------------------------------

CREATE TABLE logros (
    id              BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    nombre          VARCHAR(120) NOT NULL UNIQUE,
    descripcion     TEXT NOT NULL,
    tipo_condicion  VARCHAR(40) NOT NULL,
    valor_meta      INTEGER NOT NULL CHECK (valor_meta > 0),
    xp_bono         INTEGER NOT NULL DEFAULT 0 CHECK (xp_bono >= 0),
    icono_url       TEXT,
    activo          BOOLEAN NOT NULL DEFAULT TRUE
);

CREATE TABLE usuario_logros (
    id               BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    usuario_id       BIGINT NOT NULL REFERENCES usuarios(id) ON DELETE CASCADE,
    logro_id         BIGINT NOT NULL REFERENCES logros(id) ON DELETE RESTRICT,
    desbloqueado_en  TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    CONSTRAINT uq_usuario_logro UNIQUE (usuario_id, logro_id)
);

CREATE TABLE objetivos_estudio (
    id               BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    usuario_id       BIGINT NOT NULL REFERENCES usuarios(id) ON DELETE CASCADE,
    frecuencia       VARCHAR(15) NOT NULL CHECK (frecuencia IN ('diaria', 'semanal')),
    valor_meta       INTEGER NOT NULL CHECK (valor_meta > 0 AND valor_meta <= 100),
    progreso_actual  INTEGER NOT NULL DEFAULT 0 CHECK (progreso_actual >= 0),
    periodo_inicio   DATE NOT NULL,
    periodo_fin      DATE NOT NULL,
    estado           VARCHAR(20) NOT NULL DEFAULT 'activo'
                     CHECK (estado IN ('activo', 'cumplido', 'no_cumplido')),
    CONSTRAINT chk_objetivo_fechas CHECK (periodo_fin >= periodo_inicio)
);

CREATE TABLE retos (
    id              BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    tipo            VARCHAR(20) NOT NULL CHECK (tipo IN ('mision', 'desafio')),
    titulo          VARCHAR(150) NOT NULL,
    descripcion     TEXT NOT NULL,
    frecuencia      VARCHAR(15) CHECK (frecuencia IN ('diaria', 'semanal', 'unica')),
    valor_meta      INTEGER NOT NULL CHECK (valor_meta > 0),
    xp_recompensa   INTEGER NOT NULL DEFAULT 0 CHECK (xp_recompensa >= 0),
    recompensa_txt  VARCHAR(120),
    fecha_fin       TIMESTAMPTZ,
    activo          BOOLEAN NOT NULL DEFAULT TRUE
);

CREATE TABLE usuario_retos (
    id               BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    usuario_id       BIGINT NOT NULL REFERENCES usuarios(id) ON DELETE CASCADE,
    reto_id          BIGINT NOT NULL REFERENCES retos(id) ON DELETE RESTRICT,
    progreso_actual  INTEGER NOT NULL DEFAULT 0 CHECK (progreso_actual >= 0),
    estado           VARCHAR(20) NOT NULL DEFAULT 'en_progreso'
                     CHECK (estado IN ('en_progreso', 'completado', 'reclamado')),
    completado_en    TIMESTAMPTZ,
    CONSTRAINT uq_usuario_reto UNIQUE (usuario_id, reto_id)
);

-- -----------------------------------------------------------------------------
-- 7. ÍNDICES ESENCIALES
-- -----------------------------------------------------------------------------

CREATE INDEX idx_temas_modulo ON temas (modulo_id, orden);
CREATE INDEX idx_ejercicios_tema ON ejercicios (tema_id, tipo_ejercicio, activo);
CREATE INDEX idx_sesiones_usuario ON sesiones (usuario_id, iniciada_en DESC);
CREATE INDEX idx_intentos_usuario_tema ON intentos_ejercicios (usuario_id, tema_id, realizado_en DESC);
CREATE INDEX idx_repasos_pendientes ON repasos_programados (usuario_id, fecha_programada)
    WHERE estado = 'pendiente';

COMMIT;
