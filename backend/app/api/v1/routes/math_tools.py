from fastapi import APIRouter

from app.schemas.progress import MathEvaluateRequest, MathEvaluateResponse
from app.services.sympy_evaluator import evaluate_math_expression

router = APIRouter(prefix="/math", tags=["Motor Simbólico SymPy"])


@router.post("/evaluate", response_model=MathEvaluateResponse)
def evaluate_math(payload: MathEvaluateRequest) -> MathEvaluateResponse:
    result = evaluate_math_expression(
        tipo_ejercicio=payload.tipo_ejercicio,
        respuesta_enviada=payload.respuesta_enviada,
        respuesta_esperada=payload.respuesta_esperada,
        configuracion_json=payload.configuracion_json,
    )
    return MathEvaluateResponse(
        es_correcto=result.es_correcto,
        detalle=result.detalle,
        forma_canonica=result.forma_canonica,
    )
