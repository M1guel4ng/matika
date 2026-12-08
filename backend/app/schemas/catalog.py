from datetime import datetime
from decimal import Decimal
from typing import Any, Literal

from pydantic import BaseModel, ConfigDict, Field


class ModuloCreate(BaseModel):
    titulo: str = Field(min_length=2, max_length=150)
    descripcion: str
    nivel_categoria: Literal["basico", "intermedio", "universitario"]
    orden: int = Field(ge=1)


class ModuloOut(BaseModel):
    model_config = ConfigDict(from_attributes=True)

    id: int
    titulo: str
    descripcion: str
    nivel_categoria: str
    orden: int
    activo: bool
    creado_en: datetime


class TemaCreate(BaseModel):
    modulo_id: int
    prerrequisito_id: int | None = None
    titulo: str = Field(min_length=2, max_length=180)
    descripcion: str | None = None
    explicacion_teorica: str | None = None
    dificultad: Literal["basica", "media", "avanzada"] = "basica"
    orden: int = Field(ge=1)
    umbral_dominio: Decimal = Decimal("80.00")


class TemaOut(BaseModel):
    model_config = ConfigDict(from_attributes=True)

    id: int
    modulo_id: int
    prerrequisito_id: int | None
    titulo: str
    descripcion: str | None
    explicacion_teorica: str | None
    dificultad: str
    orden: int
    umbral_dominio: Decimal
    activo: bool


class EjercicioOpcionCreate(BaseModel):
    texto_opcion: str
    es_correcta: bool = False
    retroalimentacion_distractor: str | None = None
    orden: int = Field(default=1, ge=1)


class EjercicioOpcionOut(BaseModel):
    model_config = ConfigDict(from_attributes=True)

    id: int
    texto_opcion: str
    orden: int


class EjercicioCreate(BaseModel):
    tema_id: int
    tipo_ejercicio: Literal[
        "seleccion_multiple",
        "numerico",
        "algebraico",
        "cpa_visual",
        "guiado_pasos",
    ]
    enunciado: str
    dificultad: Literal["basica", "media", "avanzada"] = "basica"
    respuesta_esperada: str
    configuracion_json: dict[str, Any] = Field(default_factory=dict)
    retroalimentacion: str
    opciones: list[EjercicioOpcionCreate] = Field(default_factory=list)


class EjercicioOut(BaseModel):
    model_config = ConfigDict(from_attributes=True)

    id: int
    tema_id: int
    tipo_ejercicio: str
    enunciado: str
    dificultad: str
    configuracion_json: dict[str, Any]
    activo: bool
    opciones: list[EjercicioOpcionOut] = Field(default_factory=list)
