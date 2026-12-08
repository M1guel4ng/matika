from fastapi import APIRouter, Depends, HTTPException, Query, status
from sqlalchemy import select
from sqlalchemy.orm import Session, selectinload

from app.core.database import get_db
from app.core.security import require_admin
from app.models.contenido import Ejercicio, EjercicioOpcion, Modulo, Tema
from app.models.usuario import Usuario
from app.schemas.catalog import (
    EjercicioCreate,
    EjercicioOut,
    ModuloCreate,
    ModuloOut,
    TemaCreate,
    TemaOut,
)

router = APIRouter(tags=["Catálogo de Contenidos"])


@router.get("/modulos", response_model=list[ModuloOut])
def list_modulos(db: Session = Depends(get_db)) -> list[ModuloOut]:
    modulos = db.scalars(
        select(Modulo).where(Modulo.activo.is_(True)).order_by(Modulo.orden)
    ).all()
    return [ModuloOut.model_validate(m) for m in modulos]


@router.post("/modulos", response_model=ModuloOut, status_code=status.HTTP_201_CREATED)
def create_modulo(
    payload: ModuloCreate,
    db: Session = Depends(get_db),
    _: Usuario = Depends(require_admin),
) -> ModuloOut:
    modulo = Modulo(**payload.model_dump())
    db.add(modulo)
    db.commit()
    db.refresh(modulo)
    return ModuloOut.model_validate(modulo)


@router.get("/temas", response_model=list[TemaOut])
def list_temas(
    modulo_id: int | None = Query(default=None),
    db: Session = Depends(get_db),
) -> list[TemaOut]:
    stmt = select(Tema).where(Tema.activo.is_(True))
    if modulo_id is not None:
        stmt = stmt.where(Tema.modulo_id == modulo_id)
    temas = db.scalars(stmt.order_by(Tema.modulo_id, Tema.orden)).all()
    return [TemaOut.model_validate(t) for t in temas]


@router.post("/temas", response_model=TemaOut, status_code=status.HTTP_201_CREATED)
def create_tema(
    payload: TemaCreate,
    db: Session = Depends(get_db),
    _: Usuario = Depends(require_admin),
) -> TemaOut:
    modulo = db.get(Modulo, payload.modulo_id)
    if modulo is None:
        raise HTTPException(status_code=404, detail="Módulo no encontrado.")
    tema = Tema(**payload.model_dump())
    db.add(tema)
    db.commit()
    db.refresh(tema)
    return TemaOut.model_validate(tema)


@router.get("/temas/{tema_id}/ejercicios", response_model=list[EjercicioOut])
def list_ejercicios_por_tema(
    tema_id: int,
    db: Session = Depends(get_db),
) -> list[EjercicioOut]:
    tema = db.get(Tema, tema_id)
    if tema is None:
        raise HTTPException(status_code=404, detail="Tema no encontrado.")

    ejercicios = db.scalars(
        select(Ejercicio)
        .options(selectinload(Ejercicio.opciones))
        .where(Ejercicio.tema_id == tema_id, Ejercicio.activo.is_(True))
        .order_by(Ejercicio.id)
    ).all()
    return [EjercicioOut.model_validate(e) for e in ejercicios]


@router.post("/ejercicios", response_model=EjercicioOut, status_code=status.HTTP_201_CREATED)
def create_ejercicio(
    payload: EjercicioCreate,
    db: Session = Depends(get_db),
    _: Usuario = Depends(require_admin),
) -> EjercicioOut:
    tema = db.get(Tema, payload.tema_id)
    if tema is None:
        raise HTTPException(status_code=404, detail="Tema no encontrado.")

    if payload.tipo_ejercicio == "seleccion_multiple":
        correct_count = sum(1 for o in payload.opciones if o.es_correcta)
        if correct_count != 1:
            raise HTTPException(
                status_code=422,
                detail="Un ejercicio de selección múltiple debe tener exactamente una opción correcta.",
            )

    ejercicio = Ejercicio(
        tema_id=payload.tema_id,
        tipo_ejercicio=payload.tipo_ejercicio,
        enunciado=payload.enunciado,
        dificultad=payload.dificultad,
        respuesta_esperada=payload.respuesta_esperada,
        configuracion_json=payload.configuracion_json,
        retroalimentacion=payload.retroalimentacion,
    )
    db.add(ejercicio)
    db.flush()

    for opt in payload.opciones:
        db.add(
            EjercicioOpcion(
                ejercicio_id=ejercicio.id,
                texto_opcion=opt.texto_opcion,
                es_correcta=opt.es_correcta,
                retroalimentacion_distractor=opt.retroalimentacion_distractor,
                orden=opt.orden,
            )
        )

    db.commit()
    db.refresh(ejercicio)
    loaded = db.scalar(
        select(Ejercicio)
        .options(selectinload(Ejercicio.opciones))
        .where(Ejercicio.id == ejercicio.id)
    )
    return EjercicioOut.model_validate(loaded)


@router.delete("/ejercicios/{ejercicio_id}", status_code=status.HTTP_204_NO_CONTENT)
def deactivate_ejercicio(
    ejercicio_id: int,
    db: Session = Depends(get_db),
    _: Usuario = Depends(require_admin),
) -> None:
    ejercicio = db.get(Ejercicio, ejercicio_id)
    if ejercicio is None:
        raise HTTPException(status_code=404, detail="Ejercicio no encontrado.")
    ejercicio.activo = False
    db.commit()
