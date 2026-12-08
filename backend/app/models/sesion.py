from datetime import datetime
from decimal import Decimal

from sqlalchemy import (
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
    desc,
    func,
)
from sqlalchemy.orm import Mapped, mapped_column, relationship

from app.core.database import Base
from app.models.usuario import PK_INT


class Sesion(Base):
    __tablename__ = "sesiones"
    __table_args__ = (
        CheckConstraint(
            "tipo_sesion IN ('practica', 'repaso', 'repaso_entrelazado', 'desafio')",
            name="chk_sesion_tipo",
        ),
        CheckConstraint(
            "estado IN ('en_progreso', 'completada', 'abandonada')",
            name="chk_sesion_estado",
        ),
        CheckConstraint("total_ejercicios >= 0", name="chk_sesion_total_ejercicios"),
        CheckConstraint("total_aciertos >= 0", name="chk_sesion_total_aciertos"),
        CheckConstraint(
            "porcentaje_aciertos >= 0 AND porcentaje_aciertos <= 100",
            name="chk_sesion_porcentaje",
        ),
        CheckConstraint("xp_otorgado >= 0", name="chk_sesion_xp"),
        CheckConstraint("total_aciertos <= total_ejercicios", name="chk_aciertos_validos"),
        Index("idx_sesiones_usuario", "usuario_id", desc("iniciada_en")),
    )

    id: Mapped[int] = mapped_column(PK_INT, Identity(always=True), primary_key=True)
    usuario_id: Mapped[int] = mapped_column(
        PK_INT, ForeignKey("usuarios.id", ondelete="CASCADE"), nullable=False
    )
    tema_id: Mapped[int | None] = mapped_column(
        PK_INT, ForeignKey("temas.id", ondelete="RESTRICT"), nullable=True
    )
    tipo_sesion: Mapped[str] = mapped_column(String(25), nullable=False)
    estado: Mapped[str] = mapped_column(String(20), nullable=False, default="en_progreso")
    total_ejercicios: Mapped[int] = mapped_column(Integer, nullable=False, default=0)
    total_aciertos: Mapped[int] = mapped_column(Integer, nullable=False, default=0)
    porcentaje_aciertos: Mapped[Decimal] = mapped_column(
        Numeric(5, 2), nullable=False, default=Decimal("0.00")
    )
    xp_otorgado: Mapped[int] = mapped_column(Integer, nullable=False, default=0)
    iniciada_en: Mapped[datetime] = mapped_column(
        DateTime(timezone=True), nullable=False, server_default=func.now()
    )
    finalizada_en: Mapped[datetime | None] = mapped_column(DateTime(timezone=True), nullable=True)

    usuario = relationship("Usuario", back_populates="sesiones")
    tema = relationship("Tema")
    intentos = relationship(
        "IntentoEjercicio", back_populates="sesion", cascade="all, delete-orphan"
    )


class IntentoEjercicio(Base):
    __tablename__ = "intentos_ejercicios"
    __table_args__ = (
        UniqueConstraint("sesion_id", "ejercicio_id", name="uq_intento_sesion_ejercicio"),
        Index(
            "idx_intentos_usuario_tema",
            "usuario_id",
            "tema_id",
            desc("realizado_en"),
        ),
    )

    id: Mapped[int] = mapped_column(PK_INT, Identity(always=True), primary_key=True)
    sesion_id: Mapped[int] = mapped_column(
        PK_INT, ForeignKey("sesiones.id", ondelete="CASCADE"), nullable=False
    )
    usuario_id: Mapped[int] = mapped_column(
        PK_INT, ForeignKey("usuarios.id", ondelete="CASCADE"), nullable=False
    )
    ejercicio_id: Mapped[int] = mapped_column(
        PK_INT, ForeignKey("ejercicios.id", ondelete="RESTRICT"), nullable=False
    )
    tema_id: Mapped[int] = mapped_column(
        PK_INT, ForeignKey("temas.id", ondelete="RESTRICT"), nullable=False
    )
    opcion_id: Mapped[int | None] = mapped_column(
        PK_INT, ForeignKey("ejercicio_opciones.id", ondelete="SET NULL"), nullable=True
    )
    respuesta_enviada: Mapped[str] = mapped_column(Text, nullable=False)
    es_correcto: Mapped[bool] = mapped_column(Boolean, nullable=False)
    realizado_en: Mapped[datetime] = mapped_column(
        DateTime(timezone=True), nullable=False, server_default=func.now()
    )

    sesion = relationship("Sesion", back_populates="intentos")
    ejercicio = relationship("Ejercicio")
