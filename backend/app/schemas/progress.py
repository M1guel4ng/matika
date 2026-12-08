from datetime import date, datetime, time
from decimal import Decimal
from typing import Any, Literal

from pydantic import BaseModel, ConfigDict, Field


class ProgresoTemaOut(BaseModel):
    model_config = ConfigDict(from_attributes=True)

    tema_id: int
    estado: str
    total_intentos: int
    total_aciertos: int
    porcentaje_aciertos: Decimal
    sesiones_completadas: int
    ultima_practica_en: datetime | None


class RepasoOut(BaseModel):
    model_config = ConfigDict(from_attributes=True)

    id: int
    tema_id: int
    estado: str
    intervalo_dias: int
    repeticiones_consecutivas: int
    ultimo_porcentaje: Decimal | None
    fecha_programada: datetime


class HorarioRequest(BaseModel):
    dias_semana: list[int] = Field(min_length=1, max_length=7)
    hora_preferida: time
    recordatorios_activos: bool = True


class HorarioOut(BaseModel):
    model_config = ConfigDict(from_attributes=True)

    id: int
    usuario_id: int
    dias_semana: list[int]
    hora_preferida: time
    recordatorios_activos: bool


class LogroOut(BaseModel):
    id: int
    nombre: str
    descripcion: str
    tipo_condicion: str
    valor_meta: int
    xp_bono: int
    desbloqueado: bool
    desbloqueado_en: datetime | None = None


class RetoOut(BaseModel):
    id: int
    tipo: str
    titulo: str
    descripcion: str
    frecuencia: str | None
    valor_meta: int
    xp_recompensa: int
    recompensa_txt: str | None
    progreso_actual: int
    estado: str


class ObjetivoCreateRequest(BaseModel):
    frecuencia: Literal["diaria", "semanal"]
    valor_meta: int = Field(ge=1, le=100)


class ObjetivoOut(BaseModel):
    model_config = ConfigDict(from_attributes=True)

    id: int
    frecuencia: str
    valor_meta: int
    progreso_actual: int
    periodo_inicio: date
    periodo_fin: date
    estado: str


class DashboardSummaryOut(BaseModel):
    nombre: str
    xp_total: int
    nivel_actual: int
    progreso_siguiente_nivel: int
    racha_actual: int
    mejor_racha: int
    repasos_pendientes: int
    sesiones_completadas: int
    temas_dominados: int


class MathEvaluateRequest(BaseModel):
    tipo_ejercicio: Literal[
        "seleccion_multiple",
        "numerico",
        "algebraico",
        "cpa_visual",
        "guiado_pasos",
    ] = "algebraico"
    respuesta_enviada: str
    respuesta_esperada: str
    configuracion_json: dict[str, Any] = Field(default_factory=dict)


class MathEvaluateResponse(BaseModel):
    es_correcto: bool
    detalle: str
    forma_canonica: str | None = None


class AdminMetricsOut(BaseModel):
    total_usuarios: int
    total_modulos: int
    total_temas: int
    total_ejercicios: int
    total_sesiones_completadas: int
    promedio_aciertos_global: float
