from datetime import datetime
from decimal import Decimal
from typing import Any

from sqlalchemy import (
    JSON,
    Boolean,
    CheckConstraint,
    DateTime,
    ForeignKey,
    Identity,
    Index,
    Integer,
    Numeric,
    String,
    Text,
    UniqueConstraint,
    func,
    text,
)
from sqlalchemy.dialects.postgresql import JSONB
from sqlalchemy.orm import Mapped, mapped_column, relationship

from app.core.database import Base
from app.models.usuario import PK_INT


class Modulo(Base):
    __tablename__ = "modulos"
    __table_args__ = (
        CheckConstraint(
            "nivel_categoria IN ('basico', 'intermedio', 'universitario')",
            name="chk_modulo_nivel_categoria",
        ),
        CheckConstraint("orden >= 1", name="chk_modulo_orden"),
    )

    id: Mapped[int] = mapped_column(PK_INT, Identity(always=True), primary_key=True)
    titulo: Mapped[str] = mapped_column(String(150), nullable=False, unique=True)
    descripcion: Mapped[str] = mapped_column(Text, nullable=False)
    nivel_categoria: Mapped[str] = mapped_column(String(20), nullable=False)
    orden: Mapped[int] = mapped_column(Integer, nullable=False)
    activo: Mapped[bool] = mapped_column(Boolean, nullable=False, default=True)
    creado_en: Mapped[datetime] = mapped_column(
        DateTime(timezone=True), nullable=False, server_default=func.now()
    )

    temas = relationship("Tema", back_populates="modulo", order_by="Tema.orden")


class Tema(Base):
    __tablename__ = "temas"
    __table_args__ = (
        CheckConstraint(
            "dificultad IN ('basica', 'media', 'avanzada')",
            name="chk_tema_dificultad",
        ),
        CheckConstraint("orden >= 1", name="chk_tema_orden"),
        CheckConstraint(
            "umbral_dominio > 0 AND umbral_dominio <= 100",
            name="chk_tema_umbral_dominio",
        ),
        CheckConstraint(
            "prerrequisito_id IS NULL OR prerrequisito_id <> id",
            name="chk_no_autoprerrequisito",
        ),
        UniqueConstraint("modulo_id", "titulo", name="uq_tema_modulo_titulo"),
        Index("idx_temas_modulo", "modulo_id", "orden"),
    )

    id: Mapped[int] = mapped_column(PK_INT, Identity(always=True), primary_key=True)
    modulo_id: Mapped[int] = mapped_column(
        PK_INT, ForeignKey("modulos.id", ondelete="RESTRICT"), nullable=False
    )
    prerrequisito_id: Mapped[int | None] = mapped_column(
        PK_INT, ForeignKey("temas.id", ondelete="SET NULL"), nullable=True
    )
    titulo: Mapped[str] = mapped_column(String(180), nullable=False)
    descripcion: Mapped[str | None] = mapped_column(Text, nullable=True)
    explicacion_teorica: Mapped[str | None] = mapped_column(Text, nullable=True)
    dificultad: Mapped[str] = mapped_column(String(20), nullable=False, default="basica")
    orden: Mapped[int] = mapped_column(Integer, nullable=False)
    umbral_dominio: Mapped[Decimal] = mapped_column(
        Numeric(5, 2), nullable=False, default=Decimal("80.00")
    )
    activo: Mapped[bool] = mapped_column(Boolean, nullable=False, default=True)
    creado_en: Mapped[datetime] = mapped_column(
        DateTime(timezone=True), nullable=False, server_default=func.now()
    )

    modulo = relationship("Modulo", back_populates="temas")
    prerrequisito = relationship("Tema", remote_side=[id])
    ejercicios = relationship("Ejercicio", back_populates="tema")


class Ejercicio(Base):
    __tablename__ = "ejercicios"
    __table_args__ = (
        CheckConstraint(
            "tipo_ejercicio IN ('seleccion_multiple', 'numerico', 'algebraico', "
            "'cpa_visual', 'guiado_pasos')",
            name="chk_ejercicio_tipo",
        ),
        CheckConstraint(
            "dificultad IN ('basica', 'media', 'avanzada')",
            name="chk_ejercicio_dificultad",
        ),
        Index("idx_ejercicios_tema", "tema_id", "tipo_ejercicio", "activo"),
    )

    id: Mapped[int] = mapped_column(PK_INT, Identity(always=True), primary_key=True)
    tema_id: Mapped[int] = mapped_column(
        PK_INT, ForeignKey("temas.id", ondelete="RESTRICT"), nullable=False
    )
    tipo_ejercicio: Mapped[str] = mapped_column(String(30), nullable=False)
    enunciado: Mapped[str] = mapped_column(Text, nullable=False)
    dificultad: Mapped[str] = mapped_column(String(20), nullable=False, default="basica")
    respuesta_esperada: Mapped[str] = mapped_column(Text, nullable=False)
    configuracion_json: Mapped[dict[str, Any]] = mapped_column(
        JSON().with_variant(JSONB(), "postgresql"),
        nullable=False,
        default=dict,
    )
    retroalimentacion: Mapped[str] = mapped_column(Text, nullable=False)
    activo: Mapped[bool] = mapped_column(Boolean, nullable=False, default=True)
    creado_en: Mapped[datetime] = mapped_column(
        DateTime(timezone=True), nullable=False, server_default=func.now()
    )

    tema = relationship("Tema", back_populates="ejercicios")
    opciones = relationship(
        "EjercicioOpcion",
        back_populates="ejercicio",
        cascade="all, delete-orphan",
        order_by="EjercicioOpcion.orden",
    )


class EjercicioOpcion(Base):
    __tablename__ = "ejercicio_opciones"
    __table_args__ = (
        CheckConstraint("orden >= 1", name="chk_opcion_orden"),
        Index(
            "uq_una_opcion_correcta",
            "ejercicio_id",
            unique=True,
            postgresql_where=text("es_correcta = TRUE"),
            sqlite_where=text("es_correcta = 1"),
        ),
    )

    id: Mapped[int] = mapped_column(PK_INT, Identity(always=True), primary_key=True)
    ejercicio_id: Mapped[int] = mapped_column(
        PK_INT, ForeignKey("ejercicios.id", ondelete="CASCADE"), nullable=False
    )
    texto_opcion: Mapped[str] = mapped_column(Text, nullable=False)
    es_correcta: Mapped[bool] = mapped_column(Boolean, nullable=False, default=False)
    retroalimentacion_distractor: Mapped[str | None] = mapped_column(Text, nullable=True)
    orden: Mapped[int] = mapped_column(Integer, nullable=False, default=1)

    ejercicio = relationship("Ejercicio", back_populates="opciones")
