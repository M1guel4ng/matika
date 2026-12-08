"""Esquema inicial MVP del sistema Matika.

Revision ID: 001_initial_schema
Revises:
Create Date: 2026-12-08
"""
from typing import Sequence, Union

from alembic import op
import sqlalchemy as sa
from sqlalchemy.dialects import postgresql

revision: str = "001_initial_schema"
down_revision: Union[str, Sequence[str], None] = None
branch_labels: Union[str, Sequence[str], None] = None
depends_on: Union[str, Sequence[str], None] = None


def upgrade() -> None:
    op.create_table(
        "usuarios",
        sa.Column("id", sa.BigInteger(), sa.Identity(always=True), primary_key=True),
        sa.Column("nombre", sa.String(120), nullable=False),
        sa.Column("correo", sa.String(180), nullable=True, unique=True),
        sa.Column("rol", sa.String(20), nullable=False, server_default="estudiante"),
        sa.Column("nivel_partida", sa.String(20), nullable=True),
        sa.Column("xp_total", sa.Integer(), nullable=False, server_default="0"),
        sa.Column("nivel_actual", sa.Integer(), nullable=False, server_default="1"),
        sa.Column("racha_actual", sa.Integer(), nullable=False, server_default="0"),
        sa.Column("mejor_racha", sa.Integer(), nullable=False, server_default="0"),
        sa.Column("ultima_fecha_actividad", sa.Date(), nullable=True),
        sa.Column("activo", sa.Boolean(), nullable=False, server_default=sa.true()),
        sa.Column(
            "creado_en",
            sa.DateTime(timezone=True),
            nullable=False,
            server_default=sa.func.now(),
        ),
        sa.CheckConstraint("rol IN ('estudiante', 'administrador')", name="chk_usuario_rol"),
        sa.CheckConstraint(
            "nivel_partida IN ('basico', 'intermedio', 'universitario')",
            name="chk_usuario_nivel_partida",
        ),
        sa.CheckConstraint("xp_total >= 0", name="chk_usuario_xp_total"),
        sa.CheckConstraint("nivel_actual >= 1", name="chk_usuario_nivel_actual"),
        sa.CheckConstraint("racha_actual >= 0", name="chk_usuario_racha_actual"),
        sa.CheckConstraint("mejor_racha >= racha_actual", name="chk_usuario_mejor_racha"),
    )

    op.create_table(
        "modulos",
        sa.Column("id", sa.BigInteger(), sa.Identity(always=True), primary_key=True),
        sa.Column("titulo", sa.String(150), nullable=False, unique=True),
        sa.Column("descripcion", sa.Text(), nullable=False),
        sa.Column("nivel_categoria", sa.String(20), nullable=False),
        sa.Column("orden", sa.Integer(), nullable=False),
        sa.Column("activo", sa.Boolean(), nullable=False, server_default=sa.true()),
        sa.Column(
            "creado_en",
            sa.DateTime(timezone=True),
            nullable=False,
            server_default=sa.func.now(),
        ),
        sa.CheckConstraint(
            "nivel_categoria IN ('basico', 'intermedio', 'universitario')",
            name="chk_modulo_nivel_categoria",
        ),
        sa.CheckConstraint("orden >= 1", name="chk_modulo_orden"),
    )

    op.create_table(
        "temas",
        sa.Column("id", sa.BigInteger(), sa.Identity(always=True), primary_key=True),
        sa.Column(
            "modulo_id",
            sa.BigInteger(),
            sa.ForeignKey("modulos.id", ondelete="RESTRICT"),
            nullable=False,
        ),
        sa.Column(
            "prerrequisito_id",
            sa.BigInteger(),
            sa.ForeignKey("temas.id", ondelete="SET NULL"),
            nullable=True,
        ),
        sa.Column("titulo", sa.String(180), nullable=False),
        sa.Column("descripcion", sa.Text(), nullable=True),
        sa.Column("explicacion_teorica", sa.Text(), nullable=True),
        sa.Column("dificultad", sa.String(20), nullable=False, server_default="basica"),
        sa.Column("orden", sa.Integer(), nullable=False),
        sa.Column("umbral_dominio", sa.Numeric(5, 2), nullable=False, server_default="80.00"),
        sa.Column("activo", sa.Boolean(), nullable=False, server_default=sa.true()),
        sa.Column(
            "creado_en",
            sa.DateTime(timezone=True),
            nullable=False,
            server_default=sa.func.now(),
        ),
        sa.UniqueConstraint("modulo_id", "titulo", name="uq_tema_modulo_titulo"),
        sa.CheckConstraint(
            "dificultad IN ('basica', 'media', 'avanzada')",
            name="chk_tema_dificultad",
        ),
        sa.CheckConstraint("orden >= 1", name="chk_tema_orden"),
        sa.CheckConstraint(
            "umbral_dominio > 0 AND umbral_dominio <= 100",
            name="chk_tema_umbral_dominio",
        ),
        sa.CheckConstraint(
            "prerrequisito_id IS NULL OR prerrequisito_id <> id",
            name="chk_no_autoprerrequisito",
        ),
    )
    op.create_index("idx_temas_modulo", "temas", ["modulo_id", "orden"])

    op.create_table(
        "ejercicios",
        sa.Column("id", sa.BigInteger(), sa.Identity(always=True), primary_key=True),
        sa.Column(
            "tema_id",
            sa.BigInteger(),
            sa.ForeignKey("temas.id", ondelete="RESTRICT"),
            nullable=False,
        ),
        sa.Column("tipo_ejercicio", sa.String(30), nullable=False),
        sa.Column("enunciado", sa.Text(), nullable=False),
        sa.Column("dificultad", sa.String(20), nullable=False, server_default="basica"),
        sa.Column("respuesta_esperada", sa.Text(), nullable=False),
        sa.Column(
            "configuracion_json",
            postgresql.JSONB(astext_type=sa.Text()),
            nullable=False,
            server_default=sa.text("'{}'::jsonb"),
        ),
        sa.Column("retroalimentacion", sa.Text(), nullable=False),
        sa.Column("activo", sa.Boolean(), nullable=False, server_default=sa.true()),
        sa.Column(
            "creado_en",
            sa.DateTime(timezone=True),
            nullable=False,
            server_default=sa.func.now(),
        ),
        sa.CheckConstraint(
            "tipo_ejercicio IN ('seleccion_multiple', 'numerico', 'algebraico', "
            "'cpa_visual', 'guiado_pasos')",
            name="chk_ejercicio_tipo",
        ),
        sa.CheckConstraint(
            "dificultad IN ('basica', 'media', 'avanzada')",
            name="chk_ejercicio_dificultad",
        ),
    )
    op.create_index("idx_ejercicios_tema", "ejercicios", ["tema_id", "tipo_ejercicio", "activo"])

    op.create_table(
        "ejercicio_opciones",
        sa.Column("id", sa.BigInteger(), sa.Identity(always=True), primary_key=True),
        sa.Column(
            "ejercicio_id",
            sa.BigInteger(),
            sa.ForeignKey("ejercicios.id", ondelete="CASCADE"),
            nullable=False,
        ),
        sa.Column("texto_opcion", sa.Text(), nullable=False),
        sa.Column("es_correcta", sa.Boolean(), nullable=False, server_default=sa.false()),
        sa.Column("retroalimentacion_distractor", sa.Text(), nullable=True),
        sa.Column("orden", sa.Integer(), nullable=False, server_default="1"),
        sa.CheckConstraint("orden >= 1", name="chk_opcion_orden"),
    )
    op.create_index(
        "uq_una_opcion_correcta",
        "ejercicio_opciones",
        ["ejercicio_id"],
        unique=True,
        postgresql_where=sa.text("es_correcta = TRUE"),
    )

    op.create_table(
        "sesiones",
        sa.Column("id", sa.BigInteger(), sa.Identity(always=True), primary_key=True),
        sa.Column(
            "usuario_id",
            sa.BigInteger(),
            sa.ForeignKey("usuarios.id", ondelete="CASCADE"),
            nullable=False,
        ),
        sa.Column(
            "tema_id",
            sa.BigInteger(),
            sa.ForeignKey("temas.id", ondelete="RESTRICT"),
            nullable=True,
        ),
        sa.Column("tipo_sesion", sa.String(25), nullable=False),
        sa.Column("estado", sa.String(20), nullable=False, server_default="en_progreso"),
        sa.Column("total_ejercicios", sa.Integer(), nullable=False, server_default="0"),
        sa.Column("total_aciertos", sa.Integer(), nullable=False, server_default="0"),
        sa.Column(
            "porcentaje_aciertos", sa.Numeric(5, 2), nullable=False, server_default="0.00"
        ),
        sa.Column("xp_otorgado", sa.Integer(), nullable=False, server_default="0"),
        sa.Column(
            "iniciada_en",
            sa.DateTime(timezone=True),
            nullable=False,
            server_default=sa.func.now(),
        ),
        sa.Column("finalizada_en", sa.DateTime(timezone=True), nullable=True),
        sa.CheckConstraint(
            "tipo_sesion IN ('practica', 'repaso', 'repaso_entrelazado', 'desafio')",
            name="chk_sesion_tipo",
        ),
        sa.CheckConstraint(
            "estado IN ('en_progreso', 'completada', 'abandonada')",
            name="chk_sesion_estado",
        ),
        sa.CheckConstraint("total_ejercicios >= 0", name="chk_sesion_total_ejercicios"),
        sa.CheckConstraint("total_aciertos >= 0", name="chk_sesion_total_aciertos"),
        sa.CheckConstraint(
            "porcentaje_aciertos >= 0 AND porcentaje_aciertos <= 100",
            name="chk_sesion_porcentaje",
        ),
        sa.CheckConstraint("xp_otorgado >= 0", name="chk_sesion_xp"),
        sa.CheckConstraint("total_aciertos <= total_ejercicios", name="chk_aciertos_validos"),
    )
    op.create_index(
        "idx_sesiones_usuario",
        "sesiones",
        ["usuario_id", sa.text("iniciada_en DESC")],
    )

    op.create_table(
        "intentos_ejercicios",
        sa.Column("id", sa.BigInteger(), sa.Identity(always=True), primary_key=True),
        sa.Column(
            "sesion_id",
            sa.BigInteger(),
            sa.ForeignKey("sesiones.id", ondelete="CASCADE"),
            nullable=False,
        ),
        sa.Column(
            "usuario_id",
            sa.BigInteger(),
            sa.ForeignKey("usuarios.id", ondelete="CASCADE"),
            nullable=False,
        ),
        sa.Column(
            "ejercicio_id",
            sa.BigInteger(),
            sa.ForeignKey("ejercicios.id", ondelete="RESTRICT"),
            nullable=False,
        ),
        sa.Column(
            "tema_id",
            sa.BigInteger(),
            sa.ForeignKey("temas.id", ondelete="RESTRICT"),
            nullable=False,
        ),
        sa.Column(
            "opcion_id",
            sa.BigInteger(),
            sa.ForeignKey("ejercicio_opciones.id", ondelete="SET NULL"),
            nullable=True,
        ),
        sa.Column("respuesta_enviada", sa.Text(), nullable=False),
        sa.Column("es_correcto", sa.Boolean(), nullable=False),
        sa.Column(
            "realizado_en",
            sa.DateTime(timezone=True),
            nullable=False,
            server_default=sa.func.now(),
        ),
        sa.UniqueConstraint("sesion_id", "ejercicio_id", name="uq_intento_sesion_ejercicio"),
    )
    op.create_index(
        "idx_intentos_usuario_tema",
        "intentos_ejercicios",
        ["usuario_id", "tema_id", sa.text("realizado_en DESC")],
    )

    op.create_table(
        "progreso_temas",
        sa.Column("id", sa.BigInteger(), sa.Identity(always=True), primary_key=True),
        sa.Column(
            "usuario_id",
            sa.BigInteger(),
            sa.ForeignKey("usuarios.id", ondelete="CASCADE"),
            nullable=False,
        ),
        sa.Column(
            "tema_id",
            sa.BigInteger(),
            sa.ForeignKey("temas.id", ondelete="RESTRICT"),
            nullable=False,
        ),
        sa.Column("estado", sa.String(20), nullable=False, server_default="bloqueado"),
        sa.Column("total_intentos", sa.Integer(), nullable=False, server_default="0"),
        sa.Column("total_aciertos", sa.Integer(), nullable=False, server_default="0"),
        sa.Column(
            "porcentaje_aciertos", sa.Numeric(5, 2), nullable=False, server_default="0.00"
        ),
        sa.Column("sesiones_completadas", sa.Integer(), nullable=False, server_default="0"),
        sa.Column("ultima_practica_en", sa.DateTime(timezone=True), nullable=True),
        sa.UniqueConstraint("usuario_id", "tema_id", name="uq_progreso_usuario_tema"),
        sa.CheckConstraint(
            "estado IN ('bloqueado', 'disponible', 'en_progreso', 'dominado')",
            name="chk_progreso_estado",
        ),
        sa.CheckConstraint("total_intentos >= 0", name="chk_progreso_intentos"),
        sa.CheckConstraint("total_aciertos >= 0", name="chk_progreso_total_aciertos"),
        sa.CheckConstraint(
            "porcentaje_aciertos >= 0 AND porcentaje_aciertos <= 100",
            name="chk_progreso_porcentaje",
        ),
        sa.CheckConstraint("sesiones_completadas >= 0", name="chk_progreso_sesiones"),
        sa.CheckConstraint("total_aciertos <= total_intentos", name="chk_progreso_aciertos"),
    )

    op.create_table(
        "repasos_programados",
        sa.Column("id", sa.BigInteger(), sa.Identity(always=True), primary_key=True),
        sa.Column(
            "usuario_id",
            sa.BigInteger(),
            sa.ForeignKey("usuarios.id", ondelete="CASCADE"),
            nullable=False,
        ),
        sa.Column(
            "tema_id",
            sa.BigInteger(),
            sa.ForeignKey("temas.id", ondelete="RESTRICT"),
            nullable=False,
        ),
        sa.Column("estado", sa.String(20), nullable=False, server_default="pendiente"),
        sa.Column("intervalo_dias", sa.Integer(), nullable=False),
        sa.Column("repeticiones_consecutivas", sa.Integer(), nullable=False, server_default="0"),
        sa.Column("ultimo_porcentaje", sa.Numeric(5, 2), nullable=True),
        sa.Column("fecha_programada", sa.DateTime(timezone=True), nullable=False),
        sa.Column("completado_en", sa.DateTime(timezone=True), nullable=True),
        sa.Column(
            "creado_en",
            sa.DateTime(timezone=True),
            nullable=False,
            server_default=sa.func.now(),
        ),
        sa.CheckConstraint(
            "estado IN ('pendiente', 'completado', 'reprogramado')",
            name="chk_repaso_estado",
        ),
        sa.CheckConstraint("intervalo_dias >= 1", name="chk_repaso_intervalo"),
        sa.CheckConstraint("repeticiones_consecutivas >= 0", name="chk_repaso_reps"),
        sa.CheckConstraint(
            "ultimo_porcentaje >= 0 AND ultimo_porcentaje <= 100",
            name="chk_repaso_porcentaje",
        ),
    )
    op.create_index(
        "uq_repaso_pendiente_por_tema",
        "repasos_programados",
        ["usuario_id", "tema_id"],
        unique=True,
        postgresql_where=sa.text("estado = 'pendiente'"),
    )
    op.create_index(
        "idx_repasos_pendientes",
        "repasos_programados",
        ["usuario_id", "fecha_programada"],
        postgresql_where=sa.text("estado = 'pendiente'"),
    )

    op.create_table(
        "horarios_estudio",
        sa.Column("id", sa.BigInteger(), sa.Identity(always=True), primary_key=True),
        sa.Column(
            "usuario_id",
            sa.BigInteger(),
            sa.ForeignKey("usuarios.id", ondelete="CASCADE"),
            nullable=False,
            unique=True,
        ),
        sa.Column("dias_semana", postgresql.ARRAY(sa.SmallInteger()), nullable=False),
        sa.Column("hora_preferida", sa.Time(), nullable=False),
        sa.Column("recordatorios_activos", sa.Boolean(), nullable=False, server_default=sa.true()),
        sa.CheckConstraint(
            "cardinality(dias_semana) >= 1 AND dias_semana <@ ARRAY[1,2,3,4,5,6,7]::SMALLINT[]",
            name="chk_dias_validos",
        ),
    )

    op.create_table(
        "logros",
        sa.Column("id", sa.BigInteger(), sa.Identity(always=True), primary_key=True),
        sa.Column("nombre", sa.String(120), nullable=False, unique=True),
        sa.Column("descripcion", sa.Text(), nullable=False),
        sa.Column("tipo_condicion", sa.String(40), nullable=False),
        sa.Column("valor_meta", sa.Integer(), nullable=False),
        sa.Column("xp_bono", sa.Integer(), nullable=False, server_default="0"),
        sa.Column("icono_url", sa.Text(), nullable=True),
        sa.Column("activo", sa.Boolean(), nullable=False, server_default=sa.true()),
        sa.CheckConstraint("valor_meta > 0", name="chk_logro_valor_meta"),
        sa.CheckConstraint("xp_bono >= 0", name="chk_logro_xp_bono"),
    )

    op.create_table(
        "usuario_logros",
        sa.Column("id", sa.BigInteger(), sa.Identity(always=True), primary_key=True),
        sa.Column(
            "usuario_id",
            sa.BigInteger(),
            sa.ForeignKey("usuarios.id", ondelete="CASCADE"),
            nullable=False,
        ),
        sa.Column(
            "logro_id",
            sa.BigInteger(),
            sa.ForeignKey("logros.id", ondelete="RESTRICT"),
            nullable=False,
        ),
        sa.Column(
            "desbloqueado_en",
            sa.DateTime(timezone=True),
            nullable=False,
            server_default=sa.func.now(),
        ),
        sa.UniqueConstraint("usuario_id", "logro_id", name="uq_usuario_logro"),
    )

    op.create_table(
        "objetivos_estudio",
        sa.Column("id", sa.BigInteger(), sa.Identity(always=True), primary_key=True),
        sa.Column(
            "usuario_id",
            sa.BigInteger(),
            sa.ForeignKey("usuarios.id", ondelete="CASCADE"),
            nullable=False,
        ),
        sa.Column("frecuencia", sa.String(15), nullable=False),
        sa.Column("valor_meta", sa.Integer(), nullable=False),
        sa.Column("progreso_actual", sa.Integer(), nullable=False, server_default="0"),
        sa.Column("periodo_inicio", sa.Date(), nullable=False),
        sa.Column("periodo_fin", sa.Date(), nullable=False),
        sa.Column("estado", sa.String(20), nullable=False, server_default="activo"),
        sa.CheckConstraint("frecuencia IN ('diaria', 'semanal')", name="chk_objetivo_frecuencia"),
        sa.CheckConstraint("valor_meta > 0 AND valor_meta <= 100", name="chk_objetivo_meta"),
        sa.CheckConstraint("progreso_actual >= 0", name="chk_objetivo_progreso"),
        sa.CheckConstraint(
            "estado IN ('activo', 'cumplido', 'no_cumplido')",
            name="chk_objetivo_estado",
        ),
        sa.CheckConstraint("periodo_fin >= periodo_inicio", name="chk_objetivo_fechas"),
    )

    op.create_table(
        "retos",
        sa.Column("id", sa.BigInteger(), sa.Identity(always=True), primary_key=True),
        sa.Column("tipo", sa.String(20), nullable=False),
        sa.Column("titulo", sa.String(150), nullable=False),
        sa.Column("descripcion", sa.Text(), nullable=False),
        sa.Column("frecuencia", sa.String(15), nullable=True),
        sa.Column("valor_meta", sa.Integer(), nullable=False),
        sa.Column("xp_recompensa", sa.Integer(), nullable=False, server_default="0"),
        sa.Column("recompensa_txt", sa.String(120), nullable=True),
        sa.Column("fecha_fin", sa.DateTime(timezone=True), nullable=True),
        sa.Column("activo", sa.Boolean(), nullable=False, server_default=sa.true()),
        sa.CheckConstraint("tipo IN ('mision', 'desafio')", name="chk_reto_tipo"),
        sa.CheckConstraint("frecuencia IN ('diaria', 'semanal', 'unica')", name="chk_reto_frec"),
        sa.CheckConstraint("valor_meta > 0", name="chk_reto_meta"),
        sa.CheckConstraint("xp_recompensa >= 0", name="chk_reto_xp"),
    )

    op.create_table(
        "usuario_retos",
        sa.Column("id", sa.BigInteger(), sa.Identity(always=True), primary_key=True),
        sa.Column(
            "usuario_id",
            sa.BigInteger(),
            sa.ForeignKey("usuarios.id", ondelete="CASCADE"),
            nullable=False,
        ),
        sa.Column(
            "reto_id",
            sa.BigInteger(),
            sa.ForeignKey("retos.id", ondelete="RESTRICT"),
            nullable=False,
        ),
        sa.Column("progreso_actual", sa.Integer(), nullable=False, server_default="0"),
        sa.Column("estado", sa.String(20), nullable=False, server_default="en_progreso"),
        sa.Column("completado_en", sa.DateTime(timezone=True), nullable=True),
        sa.UniqueConstraint("usuario_id", "reto_id", name="uq_usuario_reto"),
        sa.CheckConstraint("progreso_actual >= 0", name="chk_usuario_reto_progreso"),
        sa.CheckConstraint(
            "estado IN ('en_progreso', 'completado', 'reclamado')",
            name="chk_usuario_reto_estado",
        ),
    )


def downgrade() -> None:
    op.drop_table("usuario_retos")
    op.drop_table("retos")
    op.drop_table("objetivos_estudio")
    op.drop_table("usuario_logros")
    op.drop_table("logros")
    op.drop_table("horarios_estudio")
    op.drop_index("idx_repasos_pendientes", table_name="repasos_programados")
    op.drop_index("uq_repaso_pendiente_por_tema", table_name="repasos_programados")
    op.drop_table("repasos_programados")
    op.drop_table("progreso_temas")
    op.drop_index("idx_intentos_usuario_tema", table_name="intentos_ejercicios")
    op.drop_table("intentos_ejercicios")
    op.drop_index("idx_sesiones_usuario", table_name="sesiones")
    op.drop_table("sesiones")
    op.drop_index("uq_una_opcion_correcta", table_name="ejercicio_opciones")
    op.drop_table("ejercicio_opciones")
    op.drop_index("idx_ejercicios_tema", table_name="ejercicios")
    op.drop_table("ejercicios")
    op.drop_index("idx_temas_modulo", table_name="temas")
    op.drop_table("temas")
    op.drop_table("modulos")
    op.drop_table("usuarios")
