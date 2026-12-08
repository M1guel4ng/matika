import 'package:material_ui/material_ui.dart';
import 'package:matika/theme/matika_theme.dart';

enum OptionVisualState {
  idle,
  selected,
  correct,
  incorrect,
}

/// Botón tipo píldora para cada alternativa de respuesta en un ejercicio.
class ExerciseOptionButton extends StatelessWidget {
  const ExerciseOptionButton({
    super.key,
    required this.label,
    required this.state,
    required this.onTap,
  });

  final String label;
  final OptionVisualState state;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final (Color bgColor, Color borderColor, Color textColor) = switch (state) {
      OptionVisualState.idle => (
          Colors.white,
          const Color(0xFF8A8A8A),
          MatikaColors.textDark,
        ),
      OptionVisualState.selected => (
          const Color(0xFFDDF4FF),
          MatikaColors.bottomBarBlue,
          const Color(0xFF0C4A6E),
        ),
      OptionVisualState.correct => (
          MatikaColors.correctGreenBg,
          MatikaColors.correctGreen,
          const Color(0xFF1E5E00),
        ),
      OptionVisualState.incorrect => (
          MatikaColors.wrongRedBg,
          MatikaColors.wrongRed,
          const Color(0xFF991B1B),
        ),
    };

    return Material(
      color: bgColor,
      borderRadius: BorderRadius.circular(28),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(28),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(28),
            border: Border.all(
              color: borderColor,
              width: state == OptionVisualState.idle ? 1.4 : 2.2,
            ),
            boxShadow: const <BoxShadow>[
              BoxShadow(
                color: Color(0x14000000),
                blurRadius: 4,
                offset: Offset(0, 2),
              ),
            ],
          ),
          child: Center(
            child: Text(
              label,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w800,
                color: textColor,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
