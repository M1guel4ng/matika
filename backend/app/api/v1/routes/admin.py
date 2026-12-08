from fastapi import APIRouter, Depends
from sqlalchemy import func, select
from sqlalchemy.orm import Session

from app.core.database import get_db
from app.core.security import require_admin
from app.models.contenido import Ejercicio, Modulo, Tema
from app.models.sesion import Sesion
from app.models.usuario import Usuario
from app.schemas.auth import UserOut
from app.schemas.progress import AdminMetricsOut

router = APIRouter(prefix="/admin", tags=["Panel Administrativo"])


@router.get("/metricas", response_model=AdminMetricsOut)
def get_admin_metrics(
    db: Session = Depends(get_db),
    _: Usuario = Depends(require_admin),
) -> AdminMetricsOut:
    total_usuarios = db.scalar(select(func.count(Usuario.id))) or 0
    total_modulos = db.scalar(select(func.count(Modulo.id)).where(Modulo.activo.is_(True))) or 0
    total_temas = db.scalar(select(func.count(Tema.id)).where(Tema.activo.is_(True))) or 0
    total_ejercicios = (
        db.scalar(select(func.count(Ejercicio.id)).where(Ejercicio.activo.is_(True))) or 0
    )
    total_sesiones = (
        db.scalar(select(func.count(Sesion.id)).where(Sesion.estado == "completada")) or 0
    )
    avg_accuracy = (
        db.scalar(
            select(func.avg(Sesion.porcentaje_aciertos)).where(Sesion.estado == "completada")
        )
        or 0.0
    )

    return AdminMetricsOut(
        total_usuarios=total_usuarios,
        total_modulos=total_modulos,
        total_temas=total_temas,
        total_ejercicios=total_ejercicios,
        total_sesiones_completadas=total_sesiones,
        promedio_aciertos_global=round(float(avg_accuracy), 2),
    )


@router.get("/usuarios", response_model=list[UserOut])
def list_users(
    db: Session = Depends(get_db),
    _: Usuario = Depends(require_admin),
) -> list[UserOut]:
    users = db.scalars(select(Usuario).order_by(Usuario.id)).all()
    return [UserOut.model_validate(u) for u in users]
