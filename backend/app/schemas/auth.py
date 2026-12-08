from datetime import date, datetime
from typing import Literal

from pydantic import BaseModel, ConfigDict, EmailStr, Field


class RegisterRequest(BaseModel):
    nombre: str = Field(min_length=2, max_length=120)
    correo: EmailStr
    password: str = Field(min_length=8, max_length=100)
    nivel_partida: Literal["basico", "intermedio", "universitario"] = "basico"


class LoginRequest(BaseModel):
    correo: EmailStr
    password: str = Field(min_length=8, max_length=100)


class UserOut(BaseModel):
    model_config = ConfigDict(from_attributes=True)

    id: int
    nombre: str
    correo: str | None
    rol: str
    nivel_partida: str | None
    xp_total: int
    nivel_actual: int
    racha_actual: int
    mejor_racha: int
    ultima_fecha_actividad: date | None
    activo: bool
    creado_en: datetime


class TokenResponse(BaseModel):
    access_token: str
    token_type: str = "bearer"
    usuario: UserOut
