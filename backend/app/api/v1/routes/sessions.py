from collections import defaultdict
from datetime import datetime, timezone
from decimal import Decimal

from fastapi import APIRouter, Depends, HTTPException, status
from sqlalchemy import select
from sqlalchemy.orm import Session, selectinload

from app.core.database import get_db
from app.core.security import get_current_user
from app.models.contenido import Ejercicio, EjercicioOpcion, Tema
from app.models.sesion import IntentoEjercicio, Sesion
from app.models.usuario import Usuario
from app.schemas.catalog import EjercicioOut
from app.schemas.session import (
    AttemptRequest,
    AttemptResultOut,
    SessionCreateRequest,
    SessionFinishOut,
    SessionOut,
    SessionStartOut,
)
from app.services.gamification import (
    evaluate_gamification_after_session,
    update_streak_and_xp,
)
from app.services.spaced_repetition import (
    schedule_or_update_review,
    update_topic_progress_and_unlocks,
)
from app.services.sympy_evaluator import evaluate_math_expression

router = APIRouter(prefix="/sesiones", tags=["Sesiones y Recuperación Activa"])


@router.post("", response_model=SessionStartOut, status_code=status.HTTP_201_CREATED)
def start_session(
    payload: SessionCreateRequest,
    db: Session = Depends(get_db),
    current_user: Usuario = Depends(get_current_user),
) -> SessionStartOut:
    stmt = (
        select(Ejercicio)
        .options(selectinload(Ejercicio.opciones))
        .where(Ejercicio.activo.is_(True))
    )
    if payload.tema_id is not None:
        tema = db.get(Tema, payload.tema_id)
        if tema is None:
            raise HTTPException(status_code=404, detail="Tema no encontrado.")
        stmt = stmt.where(Ejercicio.tema_id == payload.tema_id)

    ejercicios = db.scalars(stmt.order_by(Ejercicio.id).limit(payload.limite_ejercicios)).all()
    if not ejercicios:
        raise HTTPException(
            status_code=404,
            detail="No hay ejercicios disponibles para los criterios seleccionados.",
        )

    sesion = Sesion(
        usuario_id=current_user.id,
        tema_id=payload.tema_id,
        tipo_sesion=payload.tipo_sesion,
        estado="en_progreso",
        total_ejercicios=len(ejercicios),
        total_aciertos=0,
    )
    db.add(sesion)
    db.commit()
    db.refresh(sesion)

    return SessionStartOut(
        sesion=SessionOut.model_validate(sesion),
        ejercicios=[EjercicioOut.model_validate(e) for e in ejercicios],
    )


@router.post("/{sesion_id}/intentos", response_model=AttemptResultOut)
def submit_attempt(
    sesion_id: int,
    payload: AttemptRequest,
    db: Session = Depends(get_db),
    current_user: Usuario = Depends(get_current_user),
) -> AttemptResultOut:
    sesion = db.scalar(
        select(Sesion).where(Sesion.id == sesion_id, Sesion.usuario_id == current_user.id)
    )
    if sesion is None:
        raise HTTPException(status_code=404, detail="Sesión no encontrada.")
    if sesion.estado != "en_progreso":
        raise HTTPException(status_code=409, detail="La sesión ya fue finalizada o abandonada.")

    existing_attempt = db.scalar(
        select(IntentoEjercicio).where(
            IntentoEjercicio.sesion_id == sesion_id,
            IntentoEjercicio.ejercicio_id == payload.ejercicio_id,
        )
    )
    if existing_attempt is not None:
        raise HTTPException(
            status_code=409,
            detail="Este ejercicio ya fue respondido en la sesión actual.",
        )

    ejercicio = db.scalar(
        select(Ejercicio)
        .options(selectinload(Ejercicio.opciones))
        .where(Ejercicio.id == payload.ejercicio_id, Ejercicio.activo.is_(True))
    )
    if ejercicio is None:
        raise HTTPException(status_code=404, detail="Ejercicio no encontrado.")

    selected_option: EjercicioOpcion | None = None
    if payload.opcion_id is not None:
        selected_option = next(
            (o for o in ejercicio.opciones if o.id == payload.opcion_id),
            None,
        )
        if selected_option is None:
            raise HTTPException(
                status_code=422,
                detail="La opción seleccionada no pertenece a este ejercicio.",
            )

    if ejercicio.tipo_ejercicio == "seleccion_multiple" and selected_option is not None:
        es_correcto = selected_option.es_correcta
        detalle = (
            "Opción correcta seleccionada."
            if es_correcto
            else (
                selected_option.retroalimentacion_distractor
                or "Opción incorrecta."
            )
        )
        respuesta_enviada = selected_option.texto_opcion
    else:
        eval_result = evaluate_math_expression(
            tipo_ejercicio=ejercicio.tipo_ejercicio,
            respuesta_enviada=payload.respuesta_enviada,
            respuesta_esperada=ejercicio.respuesta_esperada,
            configuracion_json=ejercicio.configuracion_json,
        )
        es_correcto = eval_result.es_correcto
        detalle = eval_result.detalle
        respuesta_enviada = payload.respuesta_enviada

    intento = IntentoEjercicio(
        sesion_id=sesion.id,
        usuario_id=current_user.id,
        ejercicio_id=ejercicio.id,
        tema_id=ejercicio.tema_id,
        opcion_id=selected_option.id if selected_option else None,
        respuesta_enviada=respuesta_enviada,
        es_correcto=es_correcto,
    )
    db.add(intento)

    if es_correcto:
        sesion.total_aciertos += 1

    if sesion.total_ejercicios < (
        len(
            db.scalars(
                select(IntentoEjercicio.id).where(IntentoEjercicio.sesion_id == sesion.id)
            ).all()
        )
        + 1
    ):
        sesion.total_ejercicios += 1

    db.commit()
    db.refresh(intento)
    db.refresh(sesion)

    return AttemptResultOut(
        intento_id=intento.id,
        es_correcto=es_correcto,
        retroalimentacion=ejercicio.retroalimentacion,
        detalle_evaluacion=detalle,
        respuesta_correcta=ejercicio.respuesta_esperada,
        aciertos_acumulados=sesion.total_aciertos,
        ejercicios_totales=sesion.total_ejercicios,
    )


@router.post("/{sesion_id}/finalizar", response_model=SessionFinishOut)
def finish_session(
    sesion_id: int,
    db: Session = Depends(get_db),
    current_user: Usuario = Depends(get_current_user),
) -> SessionFinishOut:
    sesion = db.scalar(
        select(Sesion).where(Sesion.id == sesion_id, Sesion.usuario_id == current_user.id)
    )
    if sesion is None:
        raise HTTPException(status_code=404, detail="Sesión no encontrada.")
    if sesion.estado == "completada":
        raise HTTPException(status_code=409, detail="La sesión ya está completada.")

    intentos = db.scalars(
        select(IntentoEjercicio).where(IntentoEjercicio.sesion_id == sesion.id)
    ).all()
    if sesion.total_ejercicios == 0:
        sesion.total_ejercicios = len(intentos)

    total = max(1, sesion.total_ejercicios)
    porcentaje = (sesion.total_aciertos / total) * 100.0
    xp_otorgado = sesion.total_aciertos * 15 + (20 if sesion.total_aciertos > 0 else 5)

    sesion.estado = "completada"
    sesion.porcentaje_aciertos = Decimal(f"{porcentaje:.2f}")
    sesion.xp_otorgado = xp_otorgado
    sesion.finalizada_en = datetime.now(timezone.utc)

    update_streak_and_xp(current_user, xp_otorgado)

    # Agrupar intentos por tema para actualizar progreso y repetición espaciada
    tema_stats: dict[int, list[bool]] = defaultdict(list)
    for intento in intentos:
        tema_stats[intento.tema_id].append(intento.es_correcto)

    if not tema_stats and sesion.tema_id is not None:
        tema_stats[sesion.tema_id] = []

    temas_desbloqueados: list[int] = []
    proximo_repaso_en: datetime | None = None

    for tema_id, results in tema_stats.items():
        tema = db.get(Tema, tema_id)
        if tema is None:
            continue
        intentos_tema = len(results)
        aciertos_tema = sum(1 for r in results if r)
        _, unlocked = update_topic_progress_and_unlocks(
            db,
            usuario_id=current_user.id,
            tema=tema,
            aciertos_sesion=aciertos_tema,
            intentos_sesion=intentos_tema,
        )
        temas_desbloqueados.extend(unlocked)

        pct_tema = (aciertos_tema / intentos_tema * 100.0) if intentos_tema > 0 else porcentaje
        repaso = schedule_or_update_review(
            db,
            usuario_id=current_user.id,
            tema_id=tema_id,
            porcentaje_aciertos=pct_tema,
        )
        if proximo_repaso_en is None or repaso.fecha_programada < proximo_repaso_en:
            proximo_repaso_en = repaso.fecha_programada

    logros_desbloqueados = evaluate_gamification_after_session(
        db,
        usuario=current_user,
        sesion=sesion,
    )

    db.commit()
    db.refresh(sesion)
    db.refresh(current_user)

    return SessionFinishOut(
        sesion=SessionOut.model_validate(sesion),
        xp_total_usuario=current_user.xp_total,
        nivel_actual=current_user.nivel_actual,
        racha_actual=current_user.racha_actual,
        temas_desbloqueados=temas_desbloqueados,
        logros_desbloqueados=logros_desbloqueados,
        proximo_repaso_en=proximo_repaso_en,
    )
