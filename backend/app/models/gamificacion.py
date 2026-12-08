from datetime import date, datetime

from sqlalchemy import (
    Boolean,
    CheckConstraint,
    Date,
    DateTime,
    ForeignKey,
    Identity,
    Integer,
    String,
    Text,
    UniqueConstraint,
    func,
)
from sqlalchemy.orm import Mapped, mapped_column, relationship

from app.core.database import Base
from app.models.usuario import PK_INT


class Logro(Base):
    __tablename__ = "logros"
    __table_args__ = (
        CheckConstraint("valor_meta > 0", name="chk_logro_valor_meta"),
        CheckConstraint("xp_bono >= 0", name="chk_logro_xp_bono"),
    )

    id: Mapped[int] = mapped_column(PK_INT, Identity(always=True), primary_key=True)
    nombre: Mapped[str] = mapped_column(String(120), nullable=False, unique=True)
    descripcion: Mapped[str] = mapped_column(Text, nullable=False)
    tipo_condicion: Mapped[str] = mapped_column(String(40), nullable=False)
    valor_meta: Mapped[int] = mapped_column(Integer, nullable=False)
    xp_bono: Mapped[int] = mapped_column(Integer, nullable=False, default=0)
    icono_url: Mapped[str | None] = mapped_column(Text, nullable=True)
    activo: Mapped[bool] = mapped_column(Boolean, nullable=False, default=True)


class UsuarioLogro(Base):
    __tablename__ = "usuario_logros"
    __table_args__ = (
        UniqueConstraint("usuario_id", "logro_id", name="uq_usuario_logro"),
    )

    id: Mapped[int] = mapped_column(PK_INT, Identity(always=True), primary_key=True)
    usuario_id: Mapped[int] = mapped_column(
        PK_INT, ForeignKey("usuarios.id", ondelete="CASCADE"), nullable=False
    )
    logro_id: Mapped[int] = mapped_column(
        PK_INT, ForeignKey("logros.id", ondelete="RESTRICT"), nullable=False
    )
    desbloqueado_en: Mapped[datetime] = mapped_column(
        DateTime(timezone=True), nullable=False, server_default=func.now()
    )

    usuario = relationship("Usuario", back_populates="logros_desbloqueados")
    logro = relationship("Logro")


class ObjetivoEstudio(Base):
    __tablename__ = "objetivos_estudio"
    __table_args__ = (
        CheckConstraint("frecuencia IN ('diaria', 'semanal')", name="chk_objetivo_frecuencia"),
        CheckConstraint("valor_meta > 0 AND valor_meta <= 100", name="chk_objetivo_meta"),
        CheckConstraint("progreso_actual >= 0", name="chk_objetivo_progreso"),
        CheckConstraint(
            "estado IN ('activo', 'cumplido', 'no_cumplido')",
            name="chk_objetivo_estado",
        ),
        CheckConstraint("periodo_fin >= periodo_inicio", name="chk_objetivo_fechas"),
    )

    id: Mapped[int] = mapped_column(PK_INT, Identity(always=True), primary_key=True)
    usuario_id: Mapped[int] = mapped_column(
        PK_INT, ForeignKey("usuarios.id", ondelete="CASCADE"), nullable=False
    )
    frecuencia: Mapped[str] = mapped_column(String(15), nullable=False)
    valor_meta: Mapped[int] = mapped_column(Integer, nullable=False)
    progreso_actual: Mapped[int] = mapped_column(Integer, nullable=False, default=0)
    periodo_inicio: Mapped[date] = mapped_column(Date, nullable=False)
    periodo_fin: Mapped[date] = mapped_column(Date, nullable=False)
    estado: Mapped[str] = mapped_column(String(20), nullable=False, default="activo")

    usuario = relationship("Usuario", back_populates="objetivos")


class Reto(Base):
    __tablename__ = "retos"
    __table_args__ = (
        CheckConstraint("tipo IN ('mision', 'desafio')", name="chk_reto_tipo"),
        CheckConstraint("frecuencia IN ('diaria', 'semanal', 'unica')", name="chk_reto_frec"),
        CheckConstraint("valor_meta > 0", name="chk_reto_meta"),
        CheckConstraint("xp_recompensa >= 0", name="chk_reto_xp"),
    )

    id: Mapped[int] = mapped_column(PK_INT, Identity(always=True), primary_key=True)
    tipo: Mapped[str] = mapped_column(String(20), nullable=False)
    titulo: Mapped[str] = mapped_column(String(150), nullable=False)
    descripcion: Mapped[str] = mapped_column(Text, nullable=False)
    frecuencia: Mapped[str | None] = mapped_column(String(15), nullable=True)
    valor_meta: Mapped[int] = mapped_column(Integer, nullable=False)
    xp_recompensa: Mapped[int] = mapped_column(Integer, nullable=False, default=0)
    recompensa_txt: Mapped[str | None] = mapped_column(String(120), nullable=True)
    fecha_fin: Mapped[datetime | None] = mapped_column(DateTime(timezone=True), nullable=True)
    activo: Mapped[bool] = mapped_column(Boolean, nullable=False, default=True)


class UsuarioReto(Base):
    __tablename__ = "usuario_retos"
    __table_args__ = (
        CheckConstraint("progreso_actual >= 0", name="chk_usuario_reto_progreso"),
        CheckConstraint(
            "estado IN ('en_progreso', 'completado', 'reclamado')",
            name="chk_usuario_reto_estado",
        ),
        UniqueConstraint("usuario_id", "reto_id", name="uq_usuario_reto"),
    )

    id: Mapped[int] = mapped_column(PK_INT, Identity(always=True), primary_key=True)
    usuario_id: Mapped[int] = mapped_column(
        PK_INT, ForeignKey("usuarios.id", ondelete="CASCADE"), nullable=False
    )
    reto_id: Mapped[int] = mapped_column(
        PK_INT, ForeignKey("retos.id", ondelete="RESTRICT"), nullable=False
    )
    progreso_actual: Mapped[int] = mapped_column(Integer, nullable=False, default=0)
    estado: Mapped[str] = mapped_column(String(20), nullable=False, default="en_progreso")
    completado_en: Mapped[datetime | None] = mapped_column(DateTime(timezone=True), nullable=True)

    usuario = relationship("Usuario", back_populates="retos")
    reto = relationship("Reto")
