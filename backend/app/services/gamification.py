from datetime import date, datetime, timedelta, timezone

from sqlalchemy import func, select
from sqlalchemy.orm import Session

from app.models.gamificacion import (
    Logro,
    ObjetivoEstudio,
    Reto,
    UsuarioLogro,
    UsuarioReto,
)
from app.models.seguimiento import ProgresoTema
from app.models.sesion import Sesion
from app.models.usuario import Usuario


def update_streak_and_xp(usuario: Usuario, xp_ganado: int, today: date | None = None) -> None:
    current_day = today or datetime.now(timezone.utc).date()

    if usuario.ultima_fecha_actividad is None:
        usuario.racha_actual = 1
    elif usuario.ultima_fecha_actividad == current_day:
        if usuario.racha_actual == 0:
            usuario.racha_actual = 1
    elif usuario.ultima_fecha_actividad == current_day - timedelta(days=1):
        usuario.racha_actual += 1
    else:
        usuario.racha_actual = 1

    if usuario.racha_actual > usuario.mejor_racha:
        usuario.mejor_racha = usuario.racha_actual

    usuario.ultima_fecha_actividad = current_day
    usuario.xp_total += max(0, xp_ganado)
    usuario.nivel_actual = max(1, 1 + (usuario.xp_total // 100))


def evaluate_gamification_after_session(
    db: Session,
    *,
    usuario: Usuario,
    sesion: Sesion,
) -> list[str]:
    """Actualiza objetivos, retos activos y desbloquea logros."""
    now = datetime.now(timezone.utc)
    today = now.date()

    # 1. Objetivos de estudio activos
    objetivos = db.scalars(
        select(ObjetivoEstudio).where(
            ObjetivoEstudio.usuario_id == usuario.id,
            ObjetivoEstudio.estado == "activo",
            ObjetivoEstudio.periodo_inicio <= today,
            ObjetivoEstudio.periodo_fin >= today,
        )
    ).all()
    for obj in objetivos:
        obj.progreso_actual += 1
        if obj.progreso_actual >= obj.valor_meta:
            obj.estado = "cumplido"

    # 2. Retos / misiones activos
    retos_activos = db.scalars(select(Reto).where(Reto.activo.is_(True))).all()
    for reto in retos_activos:
        ur = db.scalar(
            select(UsuarioReto).where(
                UsuarioReto.usuario_id == usuario.id,
                UsuarioReto.reto_id == reto.id,
            )
        )
        if ur is None:
            ur = UsuarioReto(
                usuario_id=usuario.id,
                reto_id=reto.id,
                progreso_actual=0,
                estado="en_progreso",
            )
            db.add(ur)

        if ur.estado == "en_progreso":
            increment = sesion.total_aciertos if reto.tipo == "mision" else 1
            ur.progreso_actual += increment
            if ur.progreso_actual >= reto.valor_meta:
                ur.estado = "completado"
                ur.completado_en = now
                usuario.xp_total += reto.xp_recompensa
                usuario.nivel_actual = max(1, 1 + (usuario.xp_total // 100))

    # 3. Logros
    sesiones_completadas = db.scalar(
        select(func.count(Sesion.id)).where(
            Sesion.usuario_id == usuario.id,
            Sesion.estado == "completada",
        )
    ) or 0
    temas_dominados = db.scalar(
        select(func.count(ProgresoTema.id)).where(
            ProgresoTema.usuario_id == usuario.id,
            ProgresoTema.estado == "dominado",
        )
    ) or 0

    existing_logro_ids = set(
        db.scalars(
            select(UsuarioLogro.logro_id).where(UsuarioLogro.usuario_id == usuario.id)
        ).all()
    )
    logros = db.scalars(select(Logro).where(Logro.activo.is_(True))).all()

    unlocked_names: list[str] = []
    for logro in logros:
        if logro.id in existing_logro_ids:
            continue
        metric_value = switch_metric(
            tipo_condicion=logro.tipo_condicion,
            sesiones_completadas=sesiones_completadas,
            racha_actual=usuario.racha_actual,
            xp_total=usuario.xp_total,
            temas_dominados=temas_dominados,
            porcentaje_sesion=float(sesion.porcentaje_aciertos),
        )
        if metric_value >= logro.valor_meta:
            db.add(UsuarioLogro(usuario_id=usuario.id, logro_id=logro.id))
            usuario.xp_total += logro.xp_bono
            usuario.nivel_actual = max(1, 1 + (usuario.xp_total // 100))
            unlocked_names.append(logro.nombre)

    db.flush()
    return unlocked_names


def switch_metric(
    *,
    tipo_condicion: str,
    sesiones_completadas: int,
    racha_actual: int,
    xp_total: int,
    temas_dominados: int,
    porcentaje_sesion: float,
) -> float:
    mapping: dict[str, float] = {
        "sesiones_completadas": float(sesiones_completadas),
        "racha_dias": float(racha_actual),
        "xp_total": float(xp_total),
        "temas_dominados": float(temas_dominados),
        "sesion_perfecta": 1.0 if porcentaje_sesion >= 100.0 else 0.0,
    }
    return mapping.get(tipo_condicion, 0.0)
