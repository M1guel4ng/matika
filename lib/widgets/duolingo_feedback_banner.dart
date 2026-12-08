import 'package:material_ui/material_ui.dart';
import 'package:matika/theme/matika_theme.dart';

/// Panel inferior estilo Duolingo que muestra si la respuesta fue correcta o
/// incorrecta junto a su explicación y el botón para avanzar.
class DuolingoFeedbackBanner extends StatelessWidget {
  const DuolingoFeedbackBanner({
    super.key,
    required this.isCorrect,
    required this.explanation,
    required this.xpReward,
    required this.isLastExercise,
    required this.onContinue,
  });

  final bool isCorrect;
  final String explanation;
  final int xpReward;
  final bool isLastExercise;
  final VoidCallback onContinue;

  @override
  Widget build(BuildContext context) {
    final Color bgColor =
        isCorrect ? MatikaColors.correctGreenBg : MatikaColors.wrongRedBg;
    final Color accentColor =
        isCorrect ? MatikaColors.correctGreen : MatikaColors.wrongRed;
    final Color titleColor =
        isCorrect ? const Color(0xFF1F6300) : const Color(0xFF9E1C1C);

    return Container(
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(
        20,
        16,
        20,
        16 + MediaQuery.of(context).padding.bottom,
      ),
      decoration: BoxDecoration(
        color: bgColor,
        border: Border(
          top: BorderSide(color: accentColor, width: 2),
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Icon(
                isCorrect ? Icons.check_circle : Icons.cancel,
                color: accentColor,
                size: 26,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  isCorrect ? '¡Excelente! +$xpReward XP' : 'Respuesta incorrecta',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w900,
                    color: titleColor,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            explanation,
            style: TextStyle(
              fontSize: 13.5,
              height: 1.35,
              fontWeight: FontWeight.w500,
              color: titleColor,
            ),
          ),
          const SizedBox(height: 14),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: onContinue,
              style: ElevatedButton.styleFrom(
                backgroundColor: accentColor,
                foregroundColor: Colors.white,
                elevation: 0,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              child: Text(
                isLastExercise ? 'FINALIZAR SESIÓN' : 'CONTINUAR',
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 0.6,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
