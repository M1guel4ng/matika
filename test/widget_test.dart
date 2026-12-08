import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:matika/data/mock_matika_data.dart';
import 'package:matika/main.dart';
import 'package:matika/models/auth_models.dart';
import 'package:matika/providers/auth_provider.dart';
import 'package:matika/services/api_client.dart';
import 'package:matika/services/auth_service.dart';

class _FakeAuthService extends AuthService {
  _FakeAuthService()
    : super(ApiClient(baseUrl: 'http://127.0.0.1:8000/api/v1'));

  @override
  Future<AuthSession> login({
    required String email,
    required String password,
  }) async {
    if (email.trim().toLowerCase() == 'livia@matika.app' &&
        password == 'matika123') {
      return const AuthSession(
        accessToken: 'jwt-demo-token',
        usuario: AuthUser(
          id: 1,
          nombre: 'Livia Vaccaro',
          correo: 'livia@matika.app',
          rol: 'estudiante',
          nivelPartida: 'basico',
          xpTotal: 85,
          nivelActual: 1,
          rachaActual: 1,
          mejorRacha: 1,
        ),
      );
    }
    throw const AuthException('Correo o contraseña incorrectos.');
  }

  @override
  Future<AuthSession> register({
    required String name,
    required String email,
    required String password,
    required String nivelPartida,
  }) async {
    return AuthSession(
      accessToken: 'jwt-new-token',
      usuario: AuthUser(
        id: 2,
        nombre: name.trim(),
        correo: email.trim().toLowerCase(),
        rol: 'estudiante',
        nivelPartida: nivelPartida,
        xpTotal: 0,
        nivelActual: 1,
        rachaActual: 0,
        mejorRacha: 0,
      ),
    );
  }
}

void main() {
  testWidgets(
    'Flujo completo: bienvenida, login con error y éxito, 5 ejercicios y cierre de sesión',
    (WidgetTester tester) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: <Override>[
            authServiceProvider.overrideWithValue(_FakeAuthService()),
          ],
          child: const MatikaApp(),
        ),
      );

      // 1. Pantalla de bienvenida -> EMPEZAR lleva al Login
      expect(find.text('Matika'), findsWidgets);
      await tester.tap(find.text('EMPEZAR'));
      await tester.pumpAndSettle();

      expect(find.text('Iniciar sesión'), findsOneWidget);

      // 2. Probar credenciales inválidas
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Correo electrónico'),
        'livia@matika.app',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Contraseña'),
        'incorrecta',
      );
      await tester.tap(find.text('INGRESAR'));
      await tester.pumpAndSettle();

      expect(find.text('Correo o contraseña incorrectos.'), findsOneWidget);

      // 3. No mostrar atajos con usuarios demo y rechazar contraseñas cortas.
      expect(find.text('Usar cuenta demo (livia@matika.app)'), findsNothing);
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Contraseña'),
        '1234567',
      );
      await tester.tap(find.text('INGRESAR'));
      await tester.pumpAndSettle();
      expect(
        find.text('La contraseña debe tener al menos 8 caracteres.'),
        findsOneWidget,
      );

      // 4. Ingresar con una cuenta válida
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Contraseña'),
        'matika123',
      );
      await tester.tap(find.text('INGRESAR'));
      await tester.pumpAndSettle();

      // 5. Pantalla de Inicio sincronizada con el usuario autenticado
      expect(find.text('Livia Vaccaro'), findsOneWidget);
      expect(find.text('1 día'), findsOneWidget);
      expect(find.text('PRINCIPIANTE'), findsOneWidget);
      expect(find.text('85%'), findsOneWidget);
      expect(find.byTooltip('Notificaciones'), findsNothing);

      // 6. Menú rápido "+" -> ir a Temas
      await tester.tap(find.byIcon(Icons.add));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Descubrir tema'));
      await tester.pumpAndSettle();
      expect(find.text('Aritmética básica'), findsOneWidget);

      await tester.tap(find.byTooltip('Inicio'));
      await tester.pumpAndSettle();

      // 7. Completar sesión de 5 ejercicios
      await tester.tap(find.text('Empezar\nsesión'));
      await tester.pumpAndSettle();

      final exercises = MockMatikaData.coreFiveExercises;
      for (int i = 0; i < exercises.length; i++) {
        final exercise = exercises[i];
        final String correctOption = exercise.options[exercise.correctIndex];
        await tester.ensureVisible(find.text(correctOption));
        await tester.tap(find.text(correctOption));
        await tester.pump();

        await tester.tap(find.text('COMPROBAR'));
        await tester.pump();

        final bool isLast = i == exercises.length - 1;
        await tester.tap(find.text(isLast ? 'FINALIZAR SESIÓN' : 'CONTINUAR'));
        await tester.pumpAndSettle();
      }

      expect(find.text('¡Sesión completada!'), findsOneWidget);
      await tester.tap(find.text('VOLVER AL INICIO'));
      await tester.pumpAndSettle();
      expect(find.text('2 días'), findsOneWidget);

      // 8. Ir a Perfil y cerrar sesión
      await tester.tap(find.byTooltip('Perfil'));
      await tester.pumpAndSettle();
      expect(find.text('livia@matika.app'), findsOneWidget);

      await tester.ensureVisible(find.text('CERRAR SESIÓN'));
      await tester.tap(find.text('CERRAR SESIÓN'));
      await tester.pumpAndSettle();

      expect(find.text('Iniciar sesión'), findsOneWidget);
    },
  );
}
