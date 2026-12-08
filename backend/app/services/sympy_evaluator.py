from dataclasses import dataclass
import json
import re
from typing import Any

from sympy import Eq, Symbol, diff, simplify, sympify
from sympy.core.sympify import SympifyError
from sympy.parsing.sympy_parser import (
    convert_xor,
    implicit_multiplication_application,
    parse_expr,
    standard_transformations,
)

TRANSFORMATIONS = standard_transformations + (
    implicit_multiplication_application,
    convert_xor,
)

_SUPERSCRIPTS = str.maketrans({
    "⁰": "**0",
    "¹": "**1",
    "²": "**2",
    "³": "**3",
    "⁴": "**4",
    "⁵": "**5",
    "⁶": "**6",
    "⁷": "**7",
    "⁸": "**8",
    "⁹": "**9",
    "−": "-",
    "×": "*",
    "÷": "/",
})


@dataclass(slots=True)
class EvaluationResult:
    es_correcto: bool
    detalle: str
    forma_canonica: str | None = None


def normalize_math_text(raw: str) -> str:
    text = raw.strip().translate(_SUPERSCRIPTS)
    text = re.sub(r"\bsen\s*\(", "sin(", text, flags=re.IGNORECASE)
    text = re.sub(r"√\s*\(", "sqrt(", text)
    text = re.sub(r"√(\d+)", r"sqrt(\1)", text)
    text = text.replace("°", "*pi/180")
    return text


def _parse_sympy(expr_text: str) -> Any:
    normalized = normalize_math_text(expr_text)
    if "=" in normalized:
        parts = normalized.split("=")
        if len(parts) != 2:
            raise ValueError("Ecuación con múltiples signos '='.")
        lhs = parse_expr(parts[0], transformations=TRANSFORMATIONS)
        rhs = parse_expr(parts[1], transformations=TRANSFORMATIONS)
        return Eq(lhs, rhs)
    return parse_expr(normalized, transformations=TRANSFORMATIONS)


def evaluate_math_expression(
    *,
    tipo_ejercicio: str,
    respuesta_enviada: str,
    respuesta_esperada: str,
    configuracion_json: dict[str, Any] | None = None,
) -> EvaluationResult:
    config = configuracion_json or {}
    modo = str(config.get("modo", "")).lower()

    if tipo_ejercicio == "numerico":
        try:
            user_val = _parse_sympy(respuesta_enviada)
            expected_val = _parse_sympy(respuesta_esperada)
            if isinstance(user_val, Eq) or isinstance(expected_val, Eq):
                return EvaluationResult(False, "Se esperaba un valor numérico, no una ecuación.")
            diff_val = abs(complex(user_val.evalf() - expected_val.evalf()))
            tolerance = float(config.get("tolerancia", 1e-4))
            is_ok = diff_val <= tolerance
            return EvaluationResult(
                es_correcto=is_ok,
                detalle="Valor numérico equivalente." if is_ok else "El valor numérico no coincide.",
                forma_canonica=str(expected_val),
            )
        except (SympifyError, ValueError, TypeError) as exc:
            return EvaluationResult(False, f"Expresión numérica no válida: {exc}")

    if tipo_ejercicio == "algebraico":
        try:
            user_expr = _parse_sympy(respuesta_enviada)
            expected_expr = _parse_sympy(respuesta_esperada)

            # Si ambos son ecuaciones (ej. x = 2 vs 2*x = 4), comparamos equivalencia de LHS - RHS
            if isinstance(user_expr, Eq) and isinstance(expected_expr, Eq):
                ratio_ok = simplify((user_expr.lhs - user_expr.rhs) - (expected_expr.lhs - expected_expr.rhs)) == 0
                if not ratio_ok:
                    # Verifica si representan el mismo conjunto solución en la variable principal
                    var_name = str(config.get("variable", "x"))
                    var = Symbol(var_name)
                    from sympy import solve
                    ratio_ok = set(solve(user_expr, var)) == set(solve(expected_expr, var))
                return EvaluationResult(
                    es_correcto=bool(ratio_ok),
                    detalle="Ecuación equivalente." if ratio_ok else "La ecuación no es equivalente.",
                    forma_canonica=str(expected_expr),
                )

            # Si el usuario escribió "x = 2" y la esperada es "2"
            if isinstance(user_expr, Eq) and not isinstance(expected_expr, Eq):
                user_expr = user_expr.rhs if str(user_expr.lhs) == str(config.get("variable", "x")) else (user_expr.lhs - user_expr.rhs)

            if modo == "integral":
                var_name = str(config.get("variable", "x"))
                var = Symbol(var_name)
                # Quita posible constante simbólica c/C comparando derivadas respecto a la variable
                # y verificando además diferencia constante
                deriv_diff = simplify(diff(user_expr, var) - diff(expected_expr, var))
                is_ok = deriv_diff == 0
                return EvaluationResult(
                    es_correcto=bool(is_ok),
                    detalle="Antiderivada equivalente." if is_ok else "La antiderivada no coincide.",
                    forma_canonica=str(expected_expr),
                )

            diff_expr = simplify(user_expr - expected_expr)
            is_ok = diff_expr == 0
            return EvaluationResult(
                es_correcto=bool(is_ok),
                detalle="Expresión algebraica equivalente." if is_ok else "La expresión no es equivalente.",
                forma_canonica=str(simplify(expected_expr)),
            )
        except (SympifyError, ValueError, TypeError) as exc:
            return EvaluationResult(False, f"Expresión algebraica no válida: {exc}")

    if tipo_ejercicio == "cpa_visual":
        cleaned_user = respuesta_enviada.strip().lower()
        cleaned_expected = respuesta_esperada.strip().lower()
        is_ok = cleaned_user == cleaned_expected
        if not is_ok:
            try:
                is_ok = float(sympify(cleaned_user)) == float(sympify(cleaned_expected))
            except (SympifyError, ValueError, TypeError):
                is_ok = False
        return EvaluationResult(
            es_correcto=is_ok,
            detalle="Representación CPA correcta." if is_ok else "Revisa la cantidad visual representada.",
            forma_canonica=respuesta_esperada,
        )

    if tipo_ejercicio == "guiado_pasos":
        # Permite enviar JSON con pasos o la respuesta final directa
        final_answer = respuesta_enviada.strip()
        if final_answer.startswith("{") or final_answer.startswith("["):
            try:
                parsed = json.loads(final_answer)
                if isinstance(parsed, dict) and "respuesta_final" in parsed:
                    final_answer = str(parsed["respuesta_final"])
                elif isinstance(parsed, list) and parsed:
                    final_answer = str(parsed[-1])
            except json.JSONDecodeError:
                pass
        return evaluate_math_expression(
            tipo_ejercicio="algebraico",
            respuesta_enviada=final_answer,
            respuesta_esperada=respuesta_esperada,
            configuracion_json=config,
        )

    # Por defecto: comparación textual normalizada (ej. seleccion_multiple por texto)
    is_ok = normalize_math_text(respuesta_enviada).lower() == normalize_math_text(respuesta_esperada).lower()
    return EvaluationResult(
        es_correcto=is_ok,
        detalle="Respuesta correcta." if is_ok else "La respuesta seleccionada no es correcta.",
        forma_canonica=respuesta_esperada,
    )
