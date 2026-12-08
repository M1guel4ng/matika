import 'package:material_ui/material_ui.dart';
import 'package:matika/models/math_models.dart';
import 'package:matika/screens/splash_screen.dart';
import 'package:matika/theme/matika_theme.dart';

void main() {
  runApp(const MatikaApp());
}

class MatikaApp extends StatefulWidget {
  const MatikaApp({super.key});

  @override
  State<MatikaApp> createState() => _MatikaAppState();
}

class _MatikaAppState extends State<MatikaApp> {
  final MatikaAppState _appState = MatikaAppState();

  @override
  void dispose() {
    _appState.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Matika',
      debugShowCheckedModeBanner: false,
      theme: buildMatikaTheme(),
      home: SplashScreen(appState: _appState),
    );
  }
}
