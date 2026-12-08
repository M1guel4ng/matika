import 'package:material_ui/material_ui.dart';
import 'package:matika/models/math_models.dart';
import 'package:matika/theme/matika_theme.dart';

/// Pestaña de desafíos especiales, práctica aleatoria y examen final.
class ChallengesTab extends StatelessWidget {
  const ChallengesTab({
    super.key,
    required this.onLaunchMode,
  });

  final ValueChanged<SessionMode> onLaunchMode;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: MatikaColors.creamBackground,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 36),
        children: <Widget>[
          const Text(
            'Desafíos y práctica',
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w800,
              color: MatikaColors.textDark,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'Pon a prueba lo aprendido con rondas de 5 ejercicios.',
            style: TextStyle(
              fontSize: 14,
              color: MatikaColors.textMuted,
            ),
          ),
          const SizedBox(height: 20),
          _ChallengeOptionCard(
            emoji: '🔀',
            title: 'Ejercicio aleatorio',
            subtitle: 'Mezcla ejercicios de distintos temas en una ronda rápida.',
            accentColor: MatikaColors.bottomBarBlue,
            onTap: () => onLaunchMode(SessionMode.random),
          ),
          const SizedBox(height: 14),
          _ChallengeOptionCard(
            emoji: '🏔️',
            title: 'Nuevo desafío',
            subtitle: 'Supera 5 retos progresivos de aritmética a integrales.',
            accentColor: MatikaColors.challengeBlue,
            onTap: () => onLaunchMode(SessionMode.challenge),
          ),
          const SizedBox(height: 14),
          _ChallengeOptionCard(
            emoji: '😈',
            title: 'Dar examen final',
            subtitle: 'Evaluación completa con los temas más exigentes.',
            accentColor: MatikaColors.purpleCard,
            onTap: () => onLaunchMode(SessionMode.finalExam),
          ),
        ],
      ),
    );
  }
}

class _ChallengeOptionCard extends StatelessWidget {
  const _ChallengeOptionCard({
    required this.emoji,
    required this.title,
    required this.subtitle,
    required this.accentColor,
    required this.onTap,
  });

  final String emoji;
  final String title;
  final String subtitle;
  final Color accentColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: accentColor, width: 1.8),
          ),
          child: Row(
            children: <Widget>[
              Text(emoji, style: const TextStyle(fontSize: 34)),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w800,
                        color: MatikaColors.textDark,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      subtitle,
                      style: const TextStyle(
                        fontSize: 13,
                        color: MatikaColors.textMuted,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(Icons.play_arrow_rounded, color: accentColor, size: 30),
            ],
          ),
        ),
      ),
    );
  }
}
