from datetime import datetime, time
from decimal import Decimal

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
    SmallInteger,
    String,
    Time,
    UniqueConstraint,
    func,
    text,
)
from sqlalchemy.dialects.postgresql import ARRAY
from sqlalchemy.orm import Mapped, mapped_column, relationship

from app.core.database import Base
from app.models.usuario import PK_INT


class ProgresoTema(Base):
    __tablename__ = "progreso_temas"
    __table_args__ = (
        CheckConstraint(
            "estado IN ('bloqueado', 'disponible', 'en_progreso', 'dominado')",
            name="chk_progreso_estado",
        ),
        CheckConstraint("total_intentos >= 0", name="chk_progreso_intentos"),
        CheckConstraint("total_aciertos >= 0", name="chk_progreso_total_aciertos"),
        CheckConstraint(
            "porcentaje_aciertos >= 0 AND porcentaje_aciertos <= 100",
            name="chk_progreso_porcentaje",
        ),
        CheckConstraint("sesiones_completadas >= 0", name="chk_progreso_sesiones"),
        CheckConstraint("total_aciertos <= total_intentos", name="chk_progreso_aciertos"),
        UniqueConstraint("usuario_id", "tema_id", name="uq_progreso_usuario_tema"),
    )

    id: Mapped[int] = mapped_column(PK_INT, Identity(always=True), primary_key=True)
    usuario_id: Mapped[int] = mapped_column(
        PK_INT, ForeignKey("usuarios.id", ondelete="CASCADE"), nullable=False
    )
    tema_id: Mapped[int] = mapped_column(
        PK_INT, ForeignKey("temas.id", ondelete="RESTRICT"), nullable=False
    )
    estado: Mapped[str] = mapped_column(String(20), nullable=False, default="bloqueado")
    total_intentos: Mapped[int] = mapped_column(Integer, nullable=False, default=0)
    total_aciertos: Mapped[int] = mapped_column(Integer, nullable=False, default=0)
    porcentaje_aciertos: Mapped[Decimal] = mapped_column(
        Numeric(5, 2), nullable=False, default=Decimal("0.00")
    )
    sesiones_completadas: Mapped[int] = mapped_column(Integer, nullable=False, default=0)
    ultima_practica_en: Mapped[datetime | None] = mapped_column(
        DateTime(timezone=True), nullable=True
    )

    usuario = relationship("Usuario", back_populates="progreso_temas")
    tema = relationship("Tema")


class RepasoProgramado(Base):
    __tablename__ = "repasos_programados"
    __table_args__ = (
        CheckConstraint(
            "estado IN ('pendiente', 'completado', 'reprogramado')",
            name="chk_repaso_estado",
        ),
        CheckConstraint("intervalo_dias >= 1", name="chk_repaso_intervalo"),
        CheckConstraint("repeticiones_consecutivas >= 0", name="chk_repaso_reps"),
        CheckConstraint(
            "ultimo_porcentaje >= 0 AND ultimo_porcentaje <= 100",
            name="chk_repaso_porcentaje",
        ),
        Index(
            "uq_repaso_pendiente_por_tema",
            "usuario_id",
            "tema_id",
            unique=True,
            postgresql_where=text("estado = 'pendiente'"),
            sqlite_where=text("estado = 'pendiente'"),
        ),
        Index(
            "idx_repasos_pendientes",
            "usuario_id",
            "fecha_programada",
            postgresql_where=text("estado = 'pendiente'"),
            sqlite_where=text("estado = 'pendiente'"),
        ),
    )

    id: Mapped[int] = mapped_column(PK_INT, Identity(always=True), primary_key=True)
    usuario_id: Mapped[int] = mapped_column(
        PK_INT, ForeignKey("usuarios.id", ondelete="CASCADE"), nullable=False
    )
    tema_id: Mapped[int] = mapped_column(
        PK_INT, ForeignKey("temas.id", ondelete="RESTRICT"), nullable=False
    )
    estado: Mapped[str] = mapped_column(String(20), nullable=False, default="pendiente")
    intervalo_dias: Mapped[int] = mapped_column(Integer, nullable=False)
    repeticiones_consecutivas: Mapped[int] = mapped_column(Integer, nullable=False, default=0)
    ultimo_porcentaje: Mapped[Decimal | None] = mapped_column(Numeric(5, 2), nullable=True)
    fecha_programada: Mapped[datetime] = mapped_column(DateTime(timezone=True), nullable=False)
    completado_en: Mapped[datetime | None] = mapped_column(DateTime(timezone=True), nullable=True)
    creado_en: Mapped[datetime] = mapped_column(
        DateTime(timezone=True), nullable=False, server_default=func.now()
    )

    usuario = relationship("Usuario", back_populates="repasos")
    tema = relationship("Tema")


class HorarioEstudio(Base):
    __tablename__ = "horarios_estudio"

    id: Mapped[int] = mapped_column(PK_INT, Identity(always=True), primary_key=True)
    usuario_id: Mapped[int] = mapped_column(
        PK_INT, ForeignKey("usuarios.id", ondelete="CASCADE"), nullable=False, unique=True
    )
    dias_semana: Mapped[list[int]] = mapped_column(
        JSON().with_variant(ARRAY(SmallInteger), "postgresql"),
        nullable=False,
    )
    hora_preferida: Mapped[time] = mapped_column(Time, nullable=False)
    recordatorios_activos: Mapped[bool] = mapped_column(Boolean, nullable=False, default=True)

    usuario = relationship("Usuario", back_populates="horario")
