from fastapi.testclient import TestClient


def _auth_header(client: TestClient, correo: str, password: str) -> dict[str, str]:
    resp = client.post(
        "/api/v1/auth/login",
        json={"correo": correo, "password": password},
    )
    assert resp.status_code == 200
    token = resp.json()["access_token"]
    return {"Authorization": f"Bearer {token}"}


def test_health_and_catalog(client: TestClient) -> None:
    health = client.get("/health")
    assert health.status_code == 200
    assert health.json()["status"] == "ok"

    modulos = client.get("/api/v1/modulos")
    assert modulos.status_code == 200
    assert len(modulos.json()) == 3

    temas = client.get("/api/v1/temas")
    assert temas.status_code == 200
    assert len(temas.json()) == 7


def test_register_session_attempts_finish_and_spaced_repetition(client: TestClient) -> None:
    reg = client.post(
        "/api/v1/auth/register",
        json={
            "nombre": "Carlos Test",
            "correo": "carlos@matika.app",
            "password": "secret123",
            "nivel_partida": "basico",
        },
    )
    assert reg.status_code == 201
    headers = {"Authorization": f"Bearer {reg.json()['access_token']}"}

    # Consultar temas y progreso inicial
    temas = client.get("/api/v1/temas").json()
    aritmetica_id = next(t["id"] for t in temas if t["titulo"] == "Aritmética básica")

    # Iniciar sesión de práctica en Aritmética básica
    start = client.post(
        "/api/v1/sesiones",
        json={"tema_id": aritmetica_id, "tipo_sesion": "practica", "limite_ejercicios": 5},
        headers=headers,
    )
    assert start.status_code == 201
    sesion_id = start.json()["sesion"]["id"]
    ejercicios = start.json()["ejercicios"]
    assert len(ejercicios) == 2

    # Responder ambos ejercicios correctamente (numérico y CPA visual)
    answers = {"numerico": "29", "cpa_visual": "12"}
    for ej in ejercicios:
        attempt = client.post(
            f"/api/v1/sesiones/{sesion_id}/intentos",
            json={
                "ejercicio_id": ej["id"],
                "respuesta_enviada": answers[ej["tipo_ejercicio"]],
            },
            headers=headers,
        )
        assert attempt.status_code == 200
        assert attempt.json()["es_correcto"] is True

    # Finalizar sesión -> debe actualizar XP, racha, dominio y programar repaso
    finish = client.post(f"/api/v1/sesiones/{sesion_id}/finalizar", headers=headers)
    assert finish.status_code == 200
    data = finish.json()
    assert data["sesion"]["estado"] == "completada"
    assert float(data["sesion"]["porcentaje_aciertos"]) == 100.0
    assert data["xp_total_usuario"] > 0
    assert data["racha_actual"] == 1
    assert data["proximo_repaso_en"] is not None
    assert "Primeros pasos" in data["logros_desbloqueados"]
    assert len(data["temas_desbloqueados"]) >= 1

    # Repaso programado pendiente debe aparecer
    repasos = client.get("/api/v1/repasos/pendientes", headers=headers)
    assert repasos.status_code == 200
    assert len(repasos.json()) == 1

    # Actualizar horario de estudio
    horario = client.put(
        "/api/v1/horario",
        json={"dias_semana": [1, 3, 5], "hora_preferida": "18:30:00", "recordatorios_activos": True},
        headers=headers,
    )
    assert horario.status_code == 200
    assert horario.json()["dias_semana"] == [1, 3, 5]


def test_admin_metrics_and_create_exercise(client: TestClient) -> None:
    student_headers = _auth_header(client, "livia@matika.app", "matika123")
    forbidden = client.get("/api/v1/admin/metricas", headers=student_headers)
    assert forbidden.status_code == 403

    admin_headers = _auth_header(client, "admin@matika.app", "admin123")
    metrics = client.get("/api/v1/admin/metricas", headers=admin_headers)
    assert metrics.status_code == 200
    assert metrics.json()["total_temas"] == 7

    temas = client.get("/api/v1/temas").json()
    algebra_id = next(t["id"] for t in temas if t["titulo"] == "Álgebra")

    created = client.post(
        "/api/v1/ejercicios",
        json={
            "tema_id": algebra_id,
            "tipo_ejercicio": "algebraico",
            "enunciado": "Simplifica: (x + 2)^2",
            "dificultad": "media",
            "respuesta_esperada": "x^2 + 4*x + 4",
            "configuracion_json": {"modo": "simplificacion"},
            "retroalimentacion": "Aplicando producto notable (a+b)² = a² + 2ab + b².",
        },
        headers=admin_headers,
    )
    assert created.status_code == 201
    assert created.json()["tema_id"] == algebra_id
