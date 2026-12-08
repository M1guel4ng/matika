from fastapi import APIRouter, Depends, HTTPException, status
from fastapi.security import OAuth2PasswordRequestForm
from sqlalchemy import select
from sqlalchemy.orm import Session

from app.core.database import get_db
from app.core.security import (
    create_access_token,
    get_current_user,
    hash_password,
    verify_password,
)
from app.models.contenido import Tema
from app.models.seguimiento import ProgresoTema
from app.models.usuario import Usuario
from app.schemas.auth import LoginRequest, RegisterRequest, TokenResponse, UserOut

router = APIRouter(prefix="/auth", tags=["Autenticación"])


def _init_user_topic_progress(db: Session, usuario_id: int) -> None:
    temas = db.scalars(select(Tema).where(Tema.activo.is_(True))).all()
    for tema in temas:
        estado = "disponible" if tema.prerrequisito_id is None else "bloqueado"
        db.add(
            ProgresoTema(
                usuario_id=usuario_id,
                tema_id=tema.id,
                estado=estado,
            )
        )


@router.post("/register", response_model=TokenResponse, status_code=status.HTTP_201_CREATED)
def register(payload: RegisterRequest, db: Session = Depends(get_db)) -> TokenResponse:
    normalized_email = payload.correo.strip().lower()
    existing = db.scalar(select(Usuario).where(Usuario.correo == normalized_email))
    if existing is not None:
        raise HTTPException(
            status_code=status.HTTP_409_CONFLICT,
            detail="Ya existe una cuenta registrada con ese correo.",
        )

    usuario = Usuario(
        nombre=payload.nombre.strip(),
        correo=normalized_email,
        password_hash=hash_password(payload.password),
        rol="estudiante",
        nivel_partida=payload.nivel_partida,
    )
    db.add(usuario)
    db.flush()

    _init_user_topic_progress(db, usuario.id)
    db.commit()
    db.refresh(usuario)

    token = create_access_token(usuario.id, usuario.rol)
    return TokenResponse(access_token=token, usuario=UserOut.model_validate(usuario))


@router.post("/login", response_model=TokenResponse)
def login(payload: LoginRequest, db: Session = Depends(get_db)) -> TokenResponse:
    normalized_email = payload.correo.strip().lower()
    usuario = db.scalar(
        select(Usuario).where(Usuario.correo == normalized_email, Usuario.activo.is_(True))
    )
    if (
        usuario is None
        or not usuario.password_hash
        or not verify_password(payload.password, usuario.password_hash)
    ):
        raise HTTPException(
            status_code=status.HTTP_401_UNAUTHORIZED,
            detail="Correo o contraseña incorrectos.",
        )

    token = create_access_token(usuario.id, usuario.rol)
    return TokenResponse(access_token=token, usuario=UserOut.model_validate(usuario))


@router.post("/token", response_model=TokenResponse, include_in_schema=False)
def login_oauth_form(
    form_data: OAuth2PasswordRequestForm = Depends(),
    db: Session = Depends(get_db),
) -> TokenResponse:
    normalized_email = form_data.username.strip().lower()
    usuario = db.scalar(
        select(Usuario).where(Usuario.correo == normalized_email, Usuario.activo.is_(True))
    )
    if (
        usuario is None
        or not usuario.password_hash
        or not verify_password(form_data.password, usuario.password_hash)
    ):
        raise HTTPException(
            status_code=status.HTTP_401_UNAUTHORIZED,
            detail="Correo o contraseña incorrectos.",
        )
    token = create_access_token(usuario.id, usuario.rol)
    return TokenResponse(access_token=token, usuario=UserOut.model_validate(usuario))


@router.get("/me", response_model=UserOut)
def me(current_user: Usuario = Depends(get_current_user)) -> UserOut:
    return UserOut.model_validate(current_user)
