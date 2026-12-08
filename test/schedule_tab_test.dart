import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:matika/models/math_models.dart';
import 'package:matika/screens/main_shell_screen.dart';

void main() {
  testWidgets(
    'abre la agenda desde el menu lateral y administra sesiones locales',
    (WidgetTester tester) async {
      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(home: MainShellScreen(appState: MatikaAppState())),
        ),
      );
      await tester.pump();

      await tester.tap(find.byTooltip('Menú'));
      await tester.pumpAndSettle(const Duration(milliseconds: 50));
      await tester.tap(find.text('Programar sesiones'));
      await tester.pumpAndSettle(const Duration(milliseconds: 50));

      expect(find.text('Programar sesiones'), findsOneWidget);
      expect(
        find.textContaining('no se sincroniza con el servidor'),
        findsOneWidget,
      );

      await tester.drag(find.byType(ListView), const Offset(0, -500));
      await tester.pumpAndSettle(const Duration(milliseconds: 50));
      expect(find.text('Sesiones programadas (0)'), findsOneWidget);

      final Finder scheduleButton = find.text('PROGRAMAR SESIÓN');
      await tester.ensureVisible(scheduleButton);
      await tester.tap(scheduleButton);
      await tester.pump();

      expect(find.text('Sesiones programadas (1)'), findsOneWidget);
      expect(find.text('Aritmética básica'), findsWidgets);

      await tester.ensureVisible(find.byTooltip('Eliminar sesión'));
      await tester.tap(find.byTooltip('Eliminar sesión'));
      await tester.pump();

      expect(find.text('Sesiones programadas (0)'), findsOneWidget);
      expect(find.text('Aún no hay sesiones programadas.'), findsOneWidget);
    },
  );
}
