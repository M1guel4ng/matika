from datetime import datetime, timedelta, timezone

from fastapi import APIRouter, Depends, HTTPException, status
from sqlalchemy import func, select
from sqlalchemy.orm import Session

from app.core.database import get_db
from app.core.security import get_current_user
from app.models.gamificacion import (
    Logro,
    ObjetivoEstudio,
    Reto,
    UsuarioLogro,
    UsuarioReto,
)
from app.models.seguimiento import HorarioEstudio, ProgresoTema, RepasoProgramado
from app.models.sesion import Sesion
from app.models.usuario import Usuario
from app.schemas.progress import (
    DashboardSummaryOut,
    HorarioOut,
    HorarioRequest,
    LogroOut,
    ObjetivoCreateRequest,
    ObjetivoOut,
    ProgresoTemaOut,
    RepasoOut,
    RetoOut,
)

router = APIRouter(tags=["Progreso, Repasos y Gamificación"])


@router.get("/progreso/resumen", response_model=DashboardSummaryOut)
def get_dashboard_summary(
    db: Session = Depends(get_db),
    current_user: Usuario = Depends(get_current_user),
) -> DashboardSummaryOut:
    repasos_pendientes = (
        db.scalar(
            select(func.count(RepasoProgramado.id)).where(
                RepasoProgramado.usuario_id == current_user.id,
                RepasoProgramado.estado == "pendiente",
            )
        )
        or 0
    )
    sesiones_completadas = (
        db.scalar(
            select(func.count(Sesion.id)).where(
                Sesion.usuario_id == current_user.id,
                Sesion.estado == "completada",
            )
        )
        or 0
    )
    temas_dominados = (
        db.scalar(
            select(func.count(ProgresoTema.id)).where(
                ProgresoTema.usuario_id == current_user.id,
                ProgresoTema.estado == "dominado",
            )
        )
        or 0
    )

    return DashboardSummaryOut(
        nombre=current_user.nombre,
        xp_total=current_user.xp_total,
        nivel_actual=current_user.nivel_actual,
        progreso_siguiente_nivel=current_user.xp_total % 100,
        racha_actual=current_user.racha_actual,
        mejor_racha=current_user.mejor_racha,
        repasos_pendientes=repasos_pendientes,
        sesiones_completadas=sesiones_completadas,
        temas_dominados=temas_dominados,
    )


@router.get("/progreso/temas", response_model=list[ProgresoTemaOut])
def get_topics_progress(
    db: Session = Depends(get_db),
    current_user: Usuario = Depends(get_current_user),
) -> list[ProgresoTemaOut]:
    rows = db.scalars(
        select(ProgresoTema)
        .where(ProgresoTema.usuario_id == current_user.id)
        .order_by(ProgresoTema.tema_id)
    ).all()
    return [ProgresoTemaOut.model_validate(r) for r in rows]


@router.get("/repasos/pendientes", response_model=list[RepasoOut])
def get_pending_reviews(
    db: Session = Depends(get_db),
    current_user: Usuario = Depends(get_current_user),
) -> list[RepasoOut]:
    rows = db.scalars(
        select(RepasoProgramado)
        .where(
            RepasoProgramado.usuario_id == current_user.id,
            RepasoProgramado.estado == "pendiente",
        )
        .order_by(RepasoProgramado.fecha_programada)
    ).all()
    return [RepasoOut.model_validate(r) for r in rows]


@router.get("/horario", response_model=HorarioOut | None)
def get_schedule(
    db: Session = Depends(get_db),
    current_user: Usuario = Depends(get_current_user),
) -> HorarioOut | None:
    horario = db.scalar(
        select(HorarioEstudio).where(HorarioEstudio.usuario_id == current_user.id)
    )
    if horario is None:
        return None
    return HorarioOut.model_validate(horario)


@router.put("/horario", response_model=HorarioOut)
def upsert_schedule(
    payload: HorarioRequest,
    db: Session = Depends(get_db),
    current_user: Usuario = Depends(get_current_user),
) -> HorarioOut:
    if any(d < 1 or d > 7 for d in payload.dias_semana):
        raise HTTPException(
            status_code=422,
            detail="Los días de la semana deben estar entre 1 (Lunes) y 7 (Domingo).",
        )
    unique_days = sorted(set(payload.dias_semana))
    horario = db.scalar(
        select(HorarioEstudio).where(HorarioEstudio.usuario_id == current_user.id)
    )
    if horario is None:
        horario = HorarioEstudio(
            usuario_id=current_user.id,
            dias_semana=unique_days,
            hora_preferida=payload.hora_preferida,
            recordatorios_activos=payload.recordatorios_activos,
        )
        db.add(horario)
    else:
        horario.dias_semana = unique_days
        horario.hora_preferida = payload.hora_preferida
        horario.recordatorios_activos = payload.recordatorios_activos

    db.commit()
    db.refresh(horario)
    return HorarioOut.model_validate(horario)


@router.get("/gamificacion/logros", response_model=list[LogroOut])
def get_achievements(
    db: Session = Depends(get_db),
    current_user: Usuario = Depends(get_current_user),
) -> list[LogroOut]:
    logros = db.scalars(select(Logro).where(Logro.activo.is_(True)).order_by(Logro.id)).all()
    unlocked = {
        ul.logro_id: ul.desbloqueado_en
        for ul in db.scalars(
            select(UsuarioLogro).where(UsuarioLogro.usuario_id == current_user.id)
        ).all()
    }
    return [
        LogroOut(
            id=logro.id,
            nombre=logro.nombre,
            descripcion=logro.descripcion,
            tipo_condicion=logro.tipo_condicion,
            valor_meta=logro.valor_meta,
            xp_bono=logro.xp_bono,
            desbloqueado=logro.id in unlocked,
            desbloqueado_en=unlocked.get(logro.id),
        )
        for logro in logros
    ]


@router.get("/gamificacion/retos", response_model=list[RetoOut])
def get_challenges(
    db: Session = Depends(get_db),
    current_user: Usuario = Depends(get_current_user),
) -> list[RetoOut]:
    retos = db.scalars(select(Reto).where(Reto.activo.is_(True)).order_by(Reto.id)).all()
    user_retos = {
        ur.reto_id: ur
        for ur in db.scalars(
            select(UsuarioReto).where(UsuarioReto.usuario_id == current_user.id)
        ).all()
    }
    result: list[RetoOut] = []
    for r in retos:
        ur = user_retos.get(r.id)
        result.append(
            RetoOut(
                id=r.id,
                tipo=r.tipo,
                titulo=r.titulo,
                descripcion=r.descripcion,
                frecuencia=r.frecuencia,
                valor_meta=r.valor_meta,
                xp_recompensa=r.xp_recompensa,
                recompensa_txt=r.recompensa_txt,
                progreso_actual=ur.progreso_actual if ur else 0,
                estado=ur.estado if ur else "en_progreso",
            )
        )
    return result


@router.get("/gamificacion/objetivos", response_model=list[ObjetivoOut])
def list_goals(
    db: Session = Depends(get_db),
    current_user: Usuario = Depends(get_current_user),
) -> list[ObjetivoOut]:
    objetivos = db.scalars(
        select(ObjetivoEstudio)
        .where(ObjetivoEstudio.usuario_id == current_user.id)
        .order_by(ObjetivoEstudio.id.desc())
    ).all()
    return [ObjetivoOut.model_validate(o) for o in objetivos]


@router.post(
    "/gamificacion/objetivos",
    response_model=ObjetivoOut,
    status_code=status.HTTP_201_CREATED,
)
def create_goal(
    payload: ObjetivoCreateRequest,
    db: Session = Depends(get_db),
    current_user: Usuario = Depends(get_current_user),
) -> ObjetivoOut:
    today = datetime.now(timezone.utc).date()
    end_date = today if payload.frecuencia == "diaria" else today + timedelta(days=6)

    objetivo = ObjetivoEstudio(
        usuario_id=current_user.id,
        frecuencia=payload.frecuencia,
        valor_meta=payload.valor_meta,
        progreso_actual=0,
        periodo_inicio=today,
        periodo_fin=end_date,
        estado="activo",
    )
    db.add(objetivo)
    db.commit()
    db.refresh(objetivo)
    return ObjetivoOut.model_validate(objetivo)
