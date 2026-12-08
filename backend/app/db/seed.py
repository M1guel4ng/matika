from datetime import date, time, timedelta

from sqlalchemy import select
from sqlalchemy.orm import Session

from app.core.database import SessionLocal
from app.core.security import hash_password
from app.models.contenido import Ejercicio, EjercicioOpcion, Modulo, Tema
from app.models.gamificacion import Logro, ObjetivoEstudio, Reto
from app.models.seguimiento import HorarioEstudio, ProgresoTema
from app.models.usuario import Usuario


def seed_database(db: Session) -> None:
    """Carga datos iniciales de forma idempotente (sin duplicar registros)."""
    miguel = db.scalar(select(Usuario).where(Usuario.correo == "miguel@gmail.com"))
    if miguel is None:
        miguel = Usuario(
            nombre="Miguel",
            correo="miguel@gmail.com",
            password_hash=hash_password("12345678"),
            rol="estudiante",
            nivel_partida="basico",
        )
        db.add(miguel)
        db.flush()

    if db.scalar(select(Modulo.id).limit(1)) is not None:
        temas = db.scalars(select(Tema).where(Tema.activo.is_(True))).all()
        for tema in temas:
            progreso_existente = db.scalar(
                select(ProgresoTema.id).where(
                    ProgresoTema.usuario_id == miguel.id,
                    ProgresoTema.tema_id == tema.id,
                )
            )
            if progreso_existente is None:
                db.add(
                    ProgresoTema(
                        usuario_id=miguel.id,
                        tema_id=tema.id,
                        estado="disponible" if tema.prerrequisito_id is None else "bloqueado",
                    )
                )
        db.commit()
        return

    # 1. Usuarios iniciales (estudiante demo y administrador)
    estudiante = Usuario(
        nombre="Livia Vaccaro",
        correo="livia@matika.app",
        password_hash=hash_password("matika123"),
        rol="estudiante",
        nivel_partida="basico",
        xp_total=85,
        nivel_actual=1,
        racha_actual=1,
        mejor_racha=1,
        ultima_fecha_actividad=date.today(),
    )
    admin = Usuario(
        nombre="Administrador Matika",
        correo="admin@matika.app",
        password_hash=hash_password("admin123"),
        rol="administrador",
        nivel_partida="universitario",
    )
    db.add_all([estudiante, admin])
    db.flush()

    # 2. Módulos (3 niveles)
    mod_basico = Modulo(
        titulo="Fundamentos Matemáticos",
        descripcion="Base sólida en aritmética y álgebra elemental.",
        nivel_categoria="basico",
        orden=1,
    )
    mod_intermedio = Modulo(
        titulo="Funciones y Trigonometría",
        descripcion="Modelado funcional, geometría analítica y trigonometría.",
        nivel_categoria="intermedio",
        orden=2,
    )
    mod_uni = Modulo(
        titulo="Cálculo Universitario",
        descripcion="Precálculo, límites, derivadas e integrales.",
        nivel_categoria="universitario",
        orden=3,
    )
    db.add_all([mod_basico, mod_intermedio, mod_uni])
    db.flush()

    # 3. Temas (los 7 temas de la app móvil con cadena de prerrequisitos)
    t_arit = Tema(
        modulo_id=mod_basico.id,
        titulo="Aritmética básica",
        descripcion="Números, operaciones, fracciones, decimales, porcentajes, potencias y raíces.",
        explicacion_teorica="Recuerda el orden de operaciones: paréntesis, potencias, multiplicación/división y suma/resta.",
        dificultad="basica",
        orden=1,
    )
    db.add(t_arit)
    db.flush()

    t_alg = Tema(
        modulo_id=mod_basico.id,
        prerrequisito_id=t_arit.id,
        titulo="Álgebra",
        descripcion="Expresiones algebraicas, productos notables, factorización, ecuaciones e inecuaciones.",
        explicacion_teorica="Para resolver ecuaciones lineales, aísla la incógnita realizando la misma operación en ambos lados.",
        dificultad="basica",
        orden=2,
    )
    db.add(t_alg)
    db.flush()

    t_func = Tema(
        modulo_id=mod_intermedio.id,
        prerrequisito_id=t_alg.id,
        titulo="Funciones",
        descripcion="Plano cartesiano, dominio, rango, funciones lineales, cuadráticas, exponenciales y logarítmicas.",
        explicacion_teorica="Una función f(x) asigna a cada valor del dominio exactamente un valor en el codominio.",
        dificultad="media",
        orden=1,
    )
    db.add(t_func)
    db.flush()

    t_trig = Tema(
        modulo_id=mod_intermedio.id,
        prerrequisito_id=t_func.id,
        titulo="Trigonometría",
        descripcion="Ángulos, radianes, razones trigonométricas, círculo unitario e identidades.",
        explicacion_teorica="En el triángulo rectángulo: sen(θ)=opuesto/hipotenusa y cos(θ)=adyacente/hipotenusa.",
        dificultad="media",
        orden=2,
    )
    db.add(t_trig)
    db.flush()

    t_prec = Tema(
        modulo_id=mod_uni.id,
        prerrequisito_id=t_trig.id,
        titulo="Precálculo",
        descripcion="Composición e inversa de funciones, transformaciones, límites y continuidad introductoria.",
        explicacion_teorica="La composición (f ∘ g)(x) evalúa primero g(x) y luego aplica f al resultado.",
        dificultad="media",
        orden=1,
    )
    db.add(t_prec)
    db.flush()

    t_diff = Tema(
        modulo_id=mod_uni.id,
        prerrequisito_id=t_prec.id,
        titulo="Cálculo diferencial",
        descripcion="Límites, continuidad, derivadas, reglas de derivación y aplicaciones.",
        explicacion_teorica="Si un límite da 0/0, factoriza o racionaliza para simplificar antes de evaluar.",
        dificultad="avanzada",
        orden=2,
    )
    db.add(t_diff)
    db.flush()

    t_int = Tema(
        modulo_id=mod_uni.id,
        prerrequisito_id=t_diff.id,
        titulo="Cálculo integral",
        descripcion="Antiderivadas, integrales definidas e indefinidas, técnicas básicas y aplicaciones.",
        explicacion_teorica="Regla de la potencia: ∫ x^n dx = x^(n+1)/(n+1) + c para n ≠ -1.",
        dificultad="avanzada",
        orden=3,
    )
    db.add(t_int)
    db.flush()

    # 4. Progreso inicial del estudiante demo
    temas = [t_arit, t_alg, t_func, t_trig, t_prec, t_diff, t_int]
    for idx, tema in enumerate(temas):
        db.add(
            ProgresoTema(
                usuario_id=estudiante.id,
                tema_id=tema.id,
                estado="disponible" if idx < 2 else "bloqueado",
            )
        )
        db.add(
            ProgresoTema(
                usuario_id=miguel.id,
                tema_id=tema.id,
                estado="disponible" if tema.prerrequisito_id is None else "bloqueado",
            )
        )

    # 5. Banco multimodal de ejercicios (selección múltiple, numérico, algebraico SymPy, CPA visual y guiado)
    ej_alg_mc = Ejercicio(
        tema_id=t_alg.id,
        tipo_ejercicio="seleccion_multiple",
        enunciado="Resuelve la ecuación: 4 + 4x = 12",
        dificultad="basica",
        respuesta_esperada="2",
        configuracion_json={"formato": "ecuacion", "expresion": "4 + 4x = 12"},
        retroalimentacion="Restamos 4 a ambos lados: 4x = 8. Dividimos entre 4: x = 2.",
    )
    db.add(ej_alg_mc)
    db.flush()
    db.add_all([
        EjercicioOpcion(ejercicio_id=ej_alg_mc.id, texto_opcion="2", es_correcta=True, orden=1),
        EjercicioOpcion(
            ejercicio_id=ej_alg_mc.id,
            texto_opcion="5",
            es_correcta=False,
            retroalimentacion_distractor="Verifica: 4 + 4(5) = 24, no 12.",
            orden=2,
        ),
        EjercicioOpcion(
            ejercicio_id=ej_alg_mc.id,
            texto_opcion="10",
            es_correcta=False,
            retroalimentacion_distractor="Recuerda despejar primero el término constante 4.",
            orden=3,
        ),
        EjercicioOpcion(
            ejercicio_id=ej_alg_mc.id,
            texto_opcion="4",
            es_correcta=False,
            retroalimentacion_distractor="4 + 4(4) = 20, intenta dividir 8 entre 4.",
            orden=4,
        ),
    ])

    ej_arit_num = Ejercicio(
        tema_id=t_arit.id,
        tipo_ejercicio="numerico",
        enunciado="Calcula: 25% de 80 + 3²",
        dificultad="basica",
        respuesta_esperada="29",
        configuracion_json={"tolerancia": 0.001},
        retroalimentacion="El 25% de 80 es 20 y 3² es 9; 20 + 9 = 29.",
    )
    ej_arit_cpa = Ejercicio(
        tema_id=t_arit.id,
        tipo_ejercicio="cpa_visual",
        enunciado="Observa la cuadrícula CPA de 3 filas con 4 bloques cada una. ¿Cuántos bloques hay en total?",
        dificultad="basica",
        respuesta_esperada="12",
        configuracion_json={"filas": 3, "columnas": 4, "color": "#3B82F6"},
        retroalimentacion="3 grupos de 4 bloques representan 3 × 4 = 12.",
    )
    ej_trig_mc = Ejercicio(
        tema_id=t_trig.id,
        tipo_ejercicio="seleccion_multiple",
        enunciado="Calcula: sen(30°) + cos(60°)",
        dificultad="media",
        respuesta_esperada="1",
        configuracion_json={"formato": "ecuacion", "expresion": "sen(30°) + cos(60°) = ?"},
        retroalimentacion="sen(30°) = 1/2 y cos(60°) = 1/2, por lo que su suma es 1.",
    )
    db.add_all([ej_arit_num, ej_arit_cpa, ej_trig_mc])
    db.flush()
    db.add_all([
        EjercicioOpcion(ejercicio_id=ej_trig_mc.id, texto_opcion="1/2", es_correcta=False, orden=1),
        EjercicioOpcion(ejercicio_id=ej_trig_mc.id, texto_opcion="1", es_correcta=True, orden=2),
        EjercicioOpcion(ejercicio_id=ej_trig_mc.id, texto_opcion="√3/2", es_correcta=False, orden=3),
        EjercicioOpcion(ejercicio_id=ej_trig_mc.id, texto_opcion="0", es_correcta=False, orden=4),
    ])

    ej_lim_alg = Ejercicio(
        tema_id=t_diff.id,
        tipo_ejercicio="algebraico",
        enunciado="Evalúa el límite: lim_{x→2} (x² - 5x + 6) / (x - 2)",
        dificultad="avanzada",
        respuesta_esperada="-1",
        configuracion_json={
            "modo": "limite",
            "variable": "x",
            "limitTarget": "x → 2",
            "numerator": "x² − 5x + 6",
            "denominator": "x − 2",
        },
        retroalimentacion="Factorizando (x-2)(x-3)/(x-2) = x - 3; al evaluar en x = 2 resulta -1.",
    )
    ej_int_alg = Ejercicio(
        tema_id=t_int.id,
        tipo_ejercicio="algebraico",
        enunciado="Calcula la integral indefinida: ∫ (5x⁴ - 6x² + 3) dx",
        dificultad="avanzada",
        respuesta_esperada="x**5 - 2*x**3 + 3*x + c",
        configuracion_json={
            "modo": "integral",
            "variable": "x",
            "nota": "Usa una hoja para ayudarte",
        },
        retroalimentacion="Integrando término a término: x⁵ - 2x³ + 3x + c.",
    )
    ej_func_guiado = Ejercicio(
        tema_id=t_func.id,
        tipo_ejercicio="guiado_pasos",
        enunciado="Si f(x) = 3x - 4, determina el valor de f(5).",
        dificultad="media",
        respuesta_esperada="11",
        configuracion_json={
            "pasos": [
                "Sustituye x por 5 en la expresión 3x - 4.",
                "Multiplica 3 por 5 y luego resta 4.",
            ]
        },
        retroalimentacion="f(5) = 3(5) - 4 = 15 - 4 = 11.",
    )
    db.add_all([ej_lim_alg, ej_int_alg, ej_func_guiado])

    # 6. Horario, logros, objetivos y retos
    db.add(
        HorarioEstudio(
            usuario_id=estudiante.id,
            dias_semana=[1, 3, 5],
            hora_preferida=time(19, 0),
            recordatorios_activos=True,
        )
    )
    db.add_all([
        Logro(
            nombre="Primeros pasos",
            descripcion="Completa tu primera sesión de práctica en Matika.",
            tipo_condicion="sesiones_completadas",
            valor_meta=1,
            xp_bono=25,
        ),
        Logro(
            nombre="Racha imparable",
            descripcion="Alcanza una racha de 3 días practicando.",
            tipo_condicion="racha_dias",
            valor_meta=3,
            xp_bono=50,
        ),
        Logro(
            nombre="Mente perfecta",
            descripcion="Obtén 100% de aciertos en una sesión.",
            tipo_condicion="sesion_perfecta",
            valor_meta=1,
            xp_bono=40,
        ),
    ])
    db.add(
        ObjetivoEstudio(
            usuario_id=estudiante.id,
            frecuencia="diaria",
            valor_meta=1,
            progreso_actual=0,
            periodo_inicio=date.today(),
            periodo_fin=date.today() + timedelta(days=1),
            estado="activo",
        )
    )
    db.add_all([
        Reto(
            tipo="mision",
            titulo="Misión diaria de precisión",
            descripcion="Resuelve correctamente 5 ejercicios hoy.",
            frecuencia="diaria",
            valor_meta=5,
            xp_recompensa=35,
            recompensa_txt="+35 XP",
        ),
        Reto(
            tipo="desafio",
            titulo="Desafío semanal de constancia",
            descripcion="Completa 3 sesiones durante esta semana.",
            frecuencia="semanal",
            valor_meta=3,
            xp_recompensa=100,
            recompensa_txt="Insignia Constancia",
        ),
    ])

    db.commit()


def main() -> None:
    db = SessionLocal()
    try:
        seed_database(db)
        print("Seed de Matika ejecutado correctamente.")
    finally:
        db.close()


if __name__ == "__main__":
    main()
