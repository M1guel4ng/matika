from datetime import datetime, timedelta, timezone
from decimal import Decimal

from sqlalchemy import select
from sqlalchemy.orm import Session

from app.models.contenido import Tema
from app.models.seguimiento import ProgresoTema, RepasoProgramado


def compute_next_interval(
    *,
    previous_interval: int | None,
    consecutive_reps: int,
    porcentaje_aciertos: float,
) -> tuple[int, int]:
    """Calcula el siguiente intervalo (días) y repeticiones consecutivas."""
    if porcentaje_aciertos < 60.0:
        return 1, 0

    next_reps = consecutive_reps + 1
    if porcentaje_aciertos < 80.0:
        next_interval = max(1, previous_interval or 1)
        return next_interval, next_reps

    schedule = [1, 3, 7, 14, 30]
    if next_reps <= len(schedule):
        return schedule[next_reps - 1], next_reps
    return min(60, (previous_interval or 30) * 2), next_reps


def schedule_or_update_review(
    db: Session,
    *,
    usuario_id: int,
    tema_id: int,
    porcentaje_aciertos: float,
) -> RepasoProgramado:
    now = datetime.now(timezone.utc)
    existing = db.scalar(
        select(RepasoProgramado).where(
            RepasoProgramado.usuario_id == usuario_id,
            RepasoProgramado.tema_id == tema_id,
            RepasoProgramado.estado == "pendiente",
        )
    )

    prev_interval = existing.intervalo_dias if existing else None
    prev_reps = existing.repeticiones_consecutivas if existing else 0

    if existing is not None:
        existing.estado = "completado"
        existing.completado_en = now
        db.flush()

    next_interval, next_reps = compute_next_interval(
        previous_interval=prev_interval,
        consecutive_reps=prev_reps,
        porcentaje_aciertos=porcentaje_aciertos,
    )

    nuevo_repaso = RepasoProgramado(
        usuario_id=usuario_id,
        tema_id=tema_id,
        estado="pendiente",
        intervalo_dias=next_interval,
        repeticiones_consecutivas=next_reps,
        ultimo_porcentaje=Decimal(f"{porcentaje_aciertos:.2f}"),
        fecha_programada=now + timedelta(days=next_interval),
    )
    db.add(nuevo_repaso)
    db.flush()
    return nuevo_repaso


def update_topic_progress_and_unlocks(
    db: Session,
    *,
    usuario_id: int,
    tema: Tema,
    aciertos_sesion: int,
    intentos_sesion: int,
) -> tuple[ProgresoTema, list[int]]:
    now = datetime.now(timezone.utc)
    progreso = db.scalar(
        select(ProgresoTema).where(
            ProgresoTema.usuario_id == usuario_id,
            ProgresoTema.tema_id == tema.id,
        )
    )
    if progreso is None:
        progreso = ProgresoTema(
            usuario_id=usuario_id,
            tema_id=tema.id,
            estado="en_progreso",
            total_intentos=0,
            total_aciertos=0,
            porcentaje_aciertos=Decimal("0.00"),
            sesiones_completadas=0,
        )
        db.add(progreso)

    progreso.total_intentos += intentos_sesion
    progreso.total_aciertos += aciertos_sesion
    progreso.sesiones_completadas += 1
    progreso.ultima_practica_en = now

    if progreso.total_intentos > 0:
        pct = (progreso.total_aciertos / progreso.total_intentos) * 100
    else:
        pct = 0.0
    progreso.porcentaje_aciertos = Decimal(f"{pct:.2f}")

    session_pct = (aciertos_sesion / intentos_sesion * 100) if intentos_sesion > 0 else 0.0
    if pct >= float(tema.umbral_dominio) or session_pct >= float(tema.umbral_dominio):
        progreso.estado = "dominado"
    elif progreso.estado == "bloqueado" or progreso.estado == "disponible":
        progreso.estado = "en_progreso"

    db.flush()

    unlocked_topic_ids: list[int] = []
    if progreso.estado == "dominado":
        dependientes = db.scalars(
            select(Tema).where(Tema.prerrequisito_id == tema.id, Tema.activo.is_(True))
        ).all()
        for dep in dependientes:
            dep_prog = db.scalar(
                select(ProgresoTema).where(
                    ProgresoTema.usuario_id == usuario_id,
                    ProgresoTema.tema_id == dep.id,
                )
            )
            if dep_prog is None:
                db.add(
                    ProgresoTema(
                        usuario_id=usuario_id,
                        tema_id=dep.id,
                        estado="disponible",
                    )
                )
                unlocked_topic_ids.append(dep.id)
            elif dep_prog.estado == "bloqueado":
                dep_prog.estado = "disponible"
                unlocked_topic_ids.append(dep.id)
        db.flush()

    return progreso, unlocked_topic_ids
