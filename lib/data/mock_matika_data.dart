import 'dart:math';

import 'package:material_ui/material_ui.dart';
import 'package:matika/models/math_models.dart';

abstract final class MockMatikaData {
  static const List<MathTopic> topics = <MathTopic>[
    MathTopic(
      id: 'aritmetica',
      title: 'Aritmética básica',
      description:
          'Números, operaciones, fracciones, decimales, porcentajes, potencias y raíces.',
      illustration: TopicIllustrationType.arithmetic,
      accentColor: Color(0xFF4F46E5),
    ),
    MathTopic(
      id: 'algebra',
      title: 'Álgebra',
      description:
          'Expresiones algebraicas, productos notables, factorización, ecuaciones e inecuaciones.',
      illustration: TopicIllustrationType.algebra,
      accentColor: Color(0xFF0EA5E9),
    ),
    MathTopic(
      id: 'funciones',
      title: 'Funciones',
      description:
          'Plano cartesiano, dominio, rango, funciones lineales, cuadráticas, exponenciales y logarítmicas.',
      illustration: TopicIllustrationType.functions,
      accentColor: Color(0xFFF59E0B),
    ),
    MathTopic(
      id: 'trigonometria',
      title: 'Trigonometría',
      description:
          'Ángulos, radianes, razones trigonométricas, círculo unitario e identidades.',
      illustration: TopicIllustrationType.trigonometry,
      accentColor: Color(0xFFEF4444),
    ),
    MathTopic(
      id: 'precalculo',
      title: 'Precálculo',
      description:
          'Composición e inversa de funciones, transformaciones, límites y continuidad introductoria.',
      illustration: TopicIllustrationType.precalculus,
      accentColor: Color(0xFF10B981),
    ),
    MathTopic(
      id: 'calculo_diferencial',
      title: 'Cálculo diferencial',
      description:
          'Límites, continuidad, derivadas, reglas de derivación y aplicaciones.',
      illustration: TopicIllustrationType.differentialCalculus,
      accentColor: Color(0xFF8B5CF6),
    ),
    MathTopic(
      id: 'calculo_integral',
      title: 'Cálculo integral',
      description:
          'Antiderivadas, integrales definidas e indefinidas, técnicas básicas y aplicaciones.',
      illustration: TopicIllustrationType.integralCalculus,
      accentColor: Color(0xFF2563EB),
    ),
  ];

  /// Los 5 ejercicios principales de la sesión estilo Duolingo.
  static const List<MathExercise> coreFiveExercises = <MathExercise>[
    MathExercise(
      id: 'alg_1',
      topicId: 'algebra',
      topicTitle: 'Álgebra',
      expression: MathExpressionData.equation('4 + 4x = 12'),
      options: <String>['2', '5', '10', '4'],
      correctIndex: 0,
      explanation: 'Restamos 4 a ambos lados: 4x = 8. Luego dividimos entre 4: x = 2.',
    ),
    MathExercise(
      id: 'arit_1',
      topicId: 'aritmetica',
      topicTitle: 'Aritmética básica',
      expression: MathExpressionData.equation('25% de 80 + 3² = ?'),
      options: <String>['26', '31', '29', '23'],
      correctIndex: 2,
      explanation: 'El 25% de 80 es 20 y 3² es 9. Entonces 20 + 9 = 29.',
    ),
    MathExercise(
      id: 'trig_1',
      topicId: 'trigonometria',
      topicTitle: 'Trigonometría',
      expression: MathExpressionData.equation('sen(30°) + cos(60°) = ?'),
      options: <String>['1/2', '1', '√3/2', '0'],
      correctIndex: 1,
      explanation: 'sen(30°) = 1/2 y cos(60°) = 1/2. Su suma es 1/2 + 1/2 = 1.',
    ),
    MathExercise(
      id: 'lim_1',
      topicId: 'calculo_diferencial',
      topicTitle: 'Límites',
      expression: MathExpressionData.limitFraction(
        limitTarget: 'x → 2',
        numerator: 'x² − 5x + 6',
        denominator: 'x − 2',
      ),
      options: <String>['5', '10', '4', '−1'],
      correctIndex: 3,
      explanation:
          'Factorizamos x² − 5x + 6 = (x − 2)(x − 3). Simplificando (x − 2), queda x − 3 = 2 − 3 = −1.',
    ),
    MathExercise(
      id: 'int_1',
      topicId: 'calculo_integral',
      topicTitle: 'Integrales',
      noteBanner: 'Nota: Usa una hoja para ayudarte',
      expression: MathExpressionData.integral('(5x⁴ − 6x² + 3) dx'),
      options: <String>[
        'x⁵ − 2(x³) + 3x + c',
        'x² + 2x + c',
        '5x⁴ − (x³) + 3x + c',
        '5x⁴ − (x³) + c',
      ],
      correctIndex: 0,
      explanation:
          'Aplicando ∫ xⁿ dx = xⁿ⁺¹/(n+1): ∫5x⁴ dx = x⁵, ∫−6x² dx = −2x³ y ∫3 dx = 3x (+ c).',
      xpReward: 30,
    ),
  ];

  /// Ejercicios adicionales para completar temas específicos y exámenes.
  static const List<MathExercise> extraExercises = <MathExercise>[
    MathExercise(
      id: 'func_1',
      topicId: 'funciones',
      topicTitle: 'Funciones',
      expression: MathExpressionData.equation('Si f(x) = 3x − 4, ¿cuánto es f(5)?'),
      options: <String>['11', '15', '19', '7'],
      correctIndex: 0,
      explanation: 'Sustituimos x = 5: f(5) = 3(5) − 4 = 15 − 4 = 11.',
    ),
    MathExercise(
      id: 'prec_1',
      topicId: 'precalculo',
      topicTitle: 'Precálculo',
      expression: MathExpressionData.equation('Si f(x) = 2x y g(x) = x + 3, f(g(2)) = ?'),
      options: <String>['10', '7', '12', '8'],
      correctIndex: 0,
      explanation: 'Primero g(2) = 2 + 3 = 5. Luego f(5) = 2(5) = 10.',
    ),
    MathExercise(
      id: 'alg_2',
      topicId: 'algebra',
      topicTitle: 'Álgebra',
      expression: MathExpressionData.equation('x² − 9 = 0  (x > 0)'),
      options: <String>['3', '9', '6', '1'],
      correctIndex: 0,
      explanation: 'Factorizando: (x − 3)(x + 3) = 0. Como x > 0, la solución es x = 3.',
    ),
    MathExercise(
      id: 'diff_2',
      topicId: 'calculo_diferencial',
      topicTitle: 'Derivadas',
      noteBanner: 'Nota: Usa una hoja para ayudarte',
      expression: MathExpressionData.equation('d/dx (3x² + 5x − 1) = ?'),
      options: <String>['6x + 5', '3x + 5', '6x² + 5', '6x − 1'],
      correctIndex: 0,
      explanation: 'La derivada de 3x² es 6x, la de 5x es 5 y la de −1 es 0.',
    ),
  ];

  static List<MathExercise> get allExercises => <MathExercise>[
        ...coreFiveExercises,
        ...extraExercises,
      ];

  static List<MathExercise> buildSessionExercises({
    required SessionMode mode,
    String? topicId,
  }) {
    if (mode == SessionMode.byTopic && topicId != null) {
      final List<MathExercise> matching = allExercises
          .where((MathExercise e) => e.topicId == topicId)
          .toList();
      final List<MathExercise> others = allExercises
          .where((MathExercise e) => e.topicId != topicId)
          .toList();
      return <MathExercise>[...matching, ...others].take(5).toList();
    }

    if (mode == SessionMode.random) {
      final List<MathExercise> shuffled = List<MathExercise>.from(allExercises)
        ..shuffle(Random());
      return shuffled.take(5).toList();
    }

    if (mode == SessionMode.challenge) {
      return <MathExercise>[
        coreFiveExercises[1],
        coreFiveExercises[2],
        extraExercises[0],
        coreFiveExercises[3],
        coreFiveExercises[4],
      ];
    }

    if (mode == SessionMode.finalExam) {
      return <MathExercise>[
        coreFiveExercises[0],
        extraExercises[0],
        extraExercises[1],
        coreFiveExercises[3],
        coreFiveExercises[4],
      ];
    }

    return List<MathExercise>.from(coreFiveExercises);
  }
}
