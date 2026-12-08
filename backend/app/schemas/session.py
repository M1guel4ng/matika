from datetime import datetime
from decimal import Decimal
from typing import Literal

from pydantic import BaseModel, ConfigDict, Field

from app.schemas.catalog import EjercicioOut


class SessionCreateRequest(BaseModel):
    tema_id: int | None = None
    tipo_sesion: Literal["practica", "repaso", "repaso_entrelazado", "desafio"] = "practica"
    limite_ejercicios: int = Field(default=5, ge=1, le=20)


class SessionOut(BaseModel):
    model_config = ConfigDict(from_attributes=True)

    id: int
    usuario_id: int
    tema_id: int | None
    tipo_sesion: str
    estado: str
    total_ejercicios: int
    total_aciertos: int
    porcentaje_aciertos: Decimal
    xp_otorgado: int
    iniciada_en: datetime
    finalizada_en: datetime | None


class SessionStartOut(BaseModel):
    sesion: SessionOut
    ejercicios: list[EjercicioOut]


class AttemptRequest(BaseModel):
    ejercicio_id: int
    opcion_id: int | None = None
    respuesta_enviada: str = Field(min_length=1)


class AttemptResultOut(BaseModel):
    intento_id: int
    es_correcto: bool
    retroalimentacion: str
    detalle_evaluacion: str
    respuesta_correcta: str
    aciertos_acumulados: int
    ejercicios_totales: int


class SessionFinishOut(BaseModel):
    sesion: SessionOut
    xp_total_usuario: int
    nivel_actual: int
    racha_actual: int
    temas_desbloqueados: list[int]
    logros_desbloqueados: list[str]
    proximo_repaso_en: datetime | None
