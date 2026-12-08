import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:matika/providers/auth_provider.dart';
import 'package:matika/screens/splash_screen.dart';
import 'package:matika/theme/matika_theme.dart';

void main() {
  runApp(
    const ProviderScope(
      child: MatikaApp(),
    ),
  );
}

class MatikaApp extends ConsumerWidget {
  const MatikaApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Asegura que el estado de la app y autenticación estén inicializados.
    ref.watch(authProvider);

    return MaterialApp(
      title: 'Matika',
      debugShowCheckedModeBanner: false,
      theme: buildMatikaTheme(),
      home: const SplashScreen(),
    );
  }
}
