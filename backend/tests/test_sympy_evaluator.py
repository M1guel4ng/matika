from app.services.sympy_evaluator import evaluate_math_expression


def test_numeric_fraction_and_decimal_equivalence() -> None:
    res = evaluate_math_expression(
        tipo_ejercicio="numerico",
        respuesta_enviada="0.5",
        respuesta_esperada="1/2",
    )
    assert res.es_correcto is True


def test_algebraic_equation_equivalence() -> None:
    res = evaluate_math_expression(
        tipo_ejercicio="algebraico",
        respuesta_enviada="2*(x + 1)",
        respuesta_esperada="2x + 2",
    )
    assert res.es_correcto is True


def test_algebraic_integral_ignores_constant_c() -> None:
    res = evaluate_math_expression(
        tipo_ejercicio="algebraico",
        respuesta_enviada="x^5 - 2x^3 + 3x + 7",
        respuesta_esperada="x**5 - 2*x**3 + 3*x + c",
        configuracion_json={"modo": "integral", "variable": "x"},
    )
    assert res.es_correcto is True


def test_algebraic_wrong_expression() -> None:
    res = evaluate_math_expression(
        tipo_ejercicio="algebraico",
        respuesta_enviada="x^5 + 3x",
        respuesta_esperada="x**5 - 2*x**3 + 3*x + c",
        configuracion_json={"modo": "integral", "variable": "x"},
    )
    assert res.es_correcto is False


def test_guided_steps_json_and_unicode() -> None:
    res = evaluate_math_expression(
        tipo_ejercicio="guiado_pasos",
        respuesta_enviada='{"pasos": ["15 - 4"], "respuesta_final": "11"}',
        respuesta_esperada="11",
    )
    assert res.es_correcto is True
