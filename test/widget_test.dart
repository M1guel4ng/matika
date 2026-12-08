import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:matika/data/mock_matika_data.dart';
import 'package:matika/main.dart';

void main() {
  testWidgets('Flujo completo desde bienvenida hasta completar 5 ejercicios', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MatikaApp());

    // 1. Pantalla de bienvenida
    expect(find.text('Matika'), findsWidgets);
    expect(find.text('EMPEZAR'), findsOneWidget);

    await tester.tap(find.text('EMPEZAR'));
    await tester.pumpAndSettle();

    // 2. Pantalla de Inicio (Dashboard)
    expect(find.text('Livia Vaccaro'), findsOneWidget);
    expect(find.text('1 día'), findsOneWidget);
    expect(find.text('PRINCIPIANTE'), findsOneWidget);
    expect(find.text('85%'), findsOneWidget);

    // 3. Menú rápido del botón "+"
    await tester.tap(find.byIcon(Icons.add));
    await tester.pumpAndSettle();
    expect(find.text('Ejercicio aleatorio'), findsOneWidget);
    expect(find.text('Descubrir tema'), findsOneWidget);
    expect(find.text('Nuevo desafío'), findsOneWidget);
    expect(find.text('Dar examen final'), findsOneWidget);

    // Ir a Temas desde el menú rápido
    await tester.tap(find.text('Descubrir tema'));
    await tester.pumpAndSettle();
    expect(find.text('Aritmética básica'), findsOneWidget);
    expect(find.text('Álgebra'), findsOneWidget);

    // Volver a Inicio
    await tester.tap(find.byTooltip('Inicio'));
    await tester.pumpAndSettle();

    // 4. Iniciar sesión de 5 ejercicios
    await tester.tap(find.text('Empezar\nsesión'));
    await tester.pumpAndSettle();

    final exercises = MockMatikaData.coreFiveExercises;
    expect(exercises.length, 5);

    for (int i = 0; i < exercises.length; i++) {
      final exercise = exercises[i];
      expect(find.text(exercise.topicTitle), findsOneWidget);

      final String correctOption = exercise.options[exercise.correctIndex];
      await tester.ensureVisible(find.text(correctOption));
      await tester.tap(find.text(correctOption));
      await tester.pump();

      await tester.tap(find.text('COMPROBAR'));
      await tester.pump();

      expect(
        find.text('¡Excelente! +${exercise.xpReward} XP'),
        findsOneWidget,
      );

      final bool isLast = i == exercises.length - 1;
      await tester.tap(
        find.text(isLast ? 'FINALIZAR SESIÓN' : 'CONTINUAR'),
      );
      await tester.pumpAndSettle();
    }

    // 5. Resumen de sesión completada
    expect(find.text('¡Sesión completada!'), findsOneWidget);
    expect(find.text('Respondiste correctamente 5 de 5 ejercicios.'), findsOneWidget);

    await tester.tap(find.text('VOLVER AL INICIO'));
    await tester.pumpAndSettle();

    // Racha actualizada tras completar la sesión
    expect(find.text('2 días'), findsOneWidget);
  });
}
