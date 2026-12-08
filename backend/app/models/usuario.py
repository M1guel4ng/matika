from datetime import date, datetime

from sqlalchemy import (
    BigInteger,
    Boolean,
    CheckConstraint,
    Date,
    DateTime,
    Identity,
    Integer,
    String,
    func,
)
from sqlalchemy.orm import Mapped, mapped_column, relationship

from app.core.database import Base

PK_INT = BigInteger().with_variant(Integer, "sqlite")


class Usuario(Base):
    __tablename__ = "usuarios"
    __table_args__ = (
        CheckConstraint("rol IN ('estudiante', 'administrador')", name="chk_usuario_rol"),
        CheckConstraint(
            "nivel_partida IN ('basico', 'intermedio', 'universitario')",
            name="chk_usuario_nivel_partida",
        ),
        CheckConstraint("xp_total >= 0", name="chk_usuario_xp_total"),
        CheckConstraint("nivel_actual >= 1", name="chk_usuario_nivel_actual"),
        CheckConstraint("racha_actual >= 0", name="chk_usuario_racha_actual"),
        CheckConstraint("mejor_racha >= racha_actual", name="chk_usuario_mejor_racha"),
    )

    id: Mapped[int] = mapped_column(PK_INT, Identity(always=True), primary_key=True)
    nombre: Mapped[str] = mapped_column(String(120), nullable=False)
    correo: Mapped[str | None] = mapped_column(String(180), unique=True, nullable=True)
    password_hash: Mapped[str | None] = mapped_column(String(255), nullable=True)
    rol: Mapped[str] = mapped_column(String(20), nullable=False, default="estudiante")
    nivel_partida: Mapped[str | None] = mapped_column(String(20), nullable=True)
    xp_total: Mapped[int] = mapped_column(Integer, nullable=False, default=0)
    nivel_actual: Mapped[int] = mapped_column(Integer, nullable=False, default=1)
    racha_actual: Mapped[int] = mapped_column(Integer, nullable=False, default=0)
    mejor_racha: Mapped[int] = mapped_column(Integer, nullable=False, default=0)
    ultima_fecha_actividad: Mapped[date | None] = mapped_column(Date, nullable=True)
    activo: Mapped[bool] = mapped_column(Boolean, nullable=False, default=True)
    creado_en: Mapped[datetime] = mapped_column(
        DateTime(timezone=True), nullable=False, server_default=func.now()
    )

    sesiones = relationship("Sesion", back_populates="usuario", cascade="all, delete-orphan")
    progreso_temas = relationship(
        "ProgresoTema", back_populates="usuario", cascade="all, delete-orphan"
    )
    repasos = relationship(
        "RepasoProgramado", back_populates="usuario", cascade="all, delete-orphan"
    )
    horario = relationship(
        "HorarioEstudio", back_populates="usuario", uselist=False, cascade="all, delete-orphan"
    )
    logros_desbloqueados = relationship(
        "UsuarioLogro", back_populates="usuario", cascade="all, delete-orphan"
    )
    objetivos = relationship(
        "ObjetivoEstudio", back_populates="usuario", cascade="all, delete-orphan"
    )
    retos = relationship(
        "UsuarioReto", back_populates="usuario", cascade="all, delete-orphan"
    )
