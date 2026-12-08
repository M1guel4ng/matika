import 'package:material_ui/material_ui.dart';
import 'package:matika/models/math_models.dart';
import 'package:matika/screens/main_shell_screen.dart';
import 'package:matika/theme/matika_theme.dart';
import 'package:matika/widgets/matika_bird_logo.dart';
import 'package:matika/widgets/matika_wordmark.dart';

/// Pantalla de bienvenida (Splash) basada en la primera interfaz del diseño.
class SplashScreen extends StatelessWidget {
  const SplashScreen({
    super.key,
    required this.appState,
  });

  final MatikaAppState appState;

  void _goToHome(BuildContext context) {
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(
        builder: (_) => MainShellScreen(appState: appState),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 32),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: <Widget>[
                const MatikaBirdLogo(size: 118),
                const SizedBox(height: 10),
                const MatikaWordmark(fontSize: 54, strokeWidth: 7),
                const SizedBox(height: 16),
                const Text(
                  'Aprende cualquier\ntema de\nmatemáticas en\nun gran recorrido',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 18,
                    height: 1.35,
                    fontWeight: FontWeight.w500,
                    color: MatikaColors.textDark,
                  ),
                ),
                const SizedBox(height: 28),
                SizedBox(
                  width: 170,
                  height: 46,
                  child: ElevatedButton(
                    onPressed: () => _goToHome(context),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: MatikaColors.primaryButtonBlue,
                      foregroundColor: Colors.white,
                      elevation: 2,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    child: const Text(
                      'EMPEZAR',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.8,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
