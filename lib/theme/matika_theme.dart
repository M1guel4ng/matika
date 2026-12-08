import 'package:material_ui/material_ui.dart';

/// Paleta de colores y estilos visuales de Matika basados en las interfaces.
abstract final class MatikaColors {
  static const Color creamBackground = Color(0xFFEDE9D5);
  static const Color homeBackground = Color(0xFFF3F0DF);
  static const Color topBarBlue = Color(0xFF6EA9FF);
  static const Color bottomBarBlue = Color(0xFF1E67E8);
  static const Color primaryButtonBlue = Color(0xFF1D6CEB);
  static const Color brandBlue = Color(0xFF1B8EFF);
  static const Color brandGold = Color(0xFFFFC212);
  static const Color streakYellow = Color(0xFFFFE47A);
  static const Color streakYellowAccent = Color(0xFFFFD54F);
  static const Color purpleCard = Color(0xFF7B3FE4);
  static const Color purpleFab = Color(0xFF5E35D6);
  static const Color challengeBlue = Color(0xFF1C87FF);
  static const Color noteBannerBlue = Color(0xFF83BFFF);
  static const Color cardBorder = Color(0xFF8F8F8F);
  static const Color subtleBorder = Color(0xFFD6D3C4);
  static const Color textDark = Color(0xFF141414);
  static const Color textMuted = Color(0xFF52525B);

  // Colores estilo Duolingo para retroalimentación de ejercicios
  static const Color correctGreen = Color(0xFF58CC02);
  static const Color correctGreenBg = Color(0xFFD7FFB8);
  static const Color wrongRed = Color(0xFFFF4B4B);
  static const Color wrongRedBg = Color(0xFFFFDFE0);

  // Colores de la mascota
  static const Color birdBrown = Color(0xFF2D231E);
  static const Color birdBeak = Color(0xFF3A2D26);
  static const Color birdIrisBlue = Color(0xFF246BFD);
}

ThemeData buildMatikaTheme() {
  return ThemeData(
    useMaterial3: true,
    colorScheme: ColorScheme.fromSeed(
      seedColor: MatikaColors.bottomBarBlue,
      primary: MatikaColors.primaryButtonBlue,
      secondary: MatikaColors.purpleCard,
      surface: Colors.white,
    ),
    scaffoldBackgroundColor: MatikaColors.homeBackground,
    fontFamily: 'Roboto',
    textTheme: const TextTheme(
      headlineMedium: TextStyle(
        color: MatikaColors.textDark,
        fontWeight: FontWeight.w800,
      ),
      titleLarge: TextStyle(
        color: MatikaColors.textDark,
        fontWeight: FontWeight.w700,
      ),
      bodyMedium: TextStyle(
        color: MatikaColors.textDark,
      ),
    ),
  );
}
