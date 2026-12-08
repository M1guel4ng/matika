import 'package:material_ui/material_ui.dart';
import 'package:matika/theme/matika_theme.dart';

enum QuickActionType {
  randomExercise,
  discoverTopic,
  newChallenge,
  finalExam,
}

/// Menú flotante con las 4 acciones rápidas mostradas junto al botón "+".
Future<QuickActionType?> showMatikaQuickActionMenu(BuildContext context) {
  return showDialog<QuickActionType>(
    context: context,
    barrierColor: Colors.black38,
    builder: (BuildContext dialogContext) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 36),
          child: Material(
            color: Colors.transparent,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                _QuickActionTile(
                  label: 'Ejercicio aleatorio',
                  trailingEmoji: '🔀',
                  onTap: () => Navigator.of(dialogContext).pop(
                    QuickActionType.randomExercise,
                  ),
                ),
                const SizedBox(height: 10),
                _QuickActionTile(
                  label: 'Descubrir tema',
                  trailingEmoji: '📗',
                  onTap: () => Navigator.of(dialogContext).pop(
                    QuickActionType.discoverTopic,
                  ),
                ),
                const SizedBox(height: 10),
                _QuickActionTile(
                  label: 'Nuevo desafío',
                  trailingEmoji: '🏔️',
                  onTap: () => Navigator.of(dialogContext).pop(
                    QuickActionType.newChallenge,
                  ),
                ),
                const SizedBox(height: 10),
                _QuickActionTile(
                  label: 'Dar examen final',
                  trailingEmoji: '😈',
                  onTap: () => Navigator.of(dialogContext).pop(
                    QuickActionType.finalExam,
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    },
  );
}

class _QuickActionTile extends StatelessWidget {
  const _QuickActionTile({
    required this.label,
    required this.trailingEmoji,
    required this.onTap,
  });

  final String label;
  final String trailingEmoji;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
        decoration: BoxDecoration(
          color: const Color(0xFFE7E8EC),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: const Color(0xFFB8BCC6), width: 1.2),
          boxShadow: const <BoxShadow>[
            BoxShadow(
              color: Color(0x26000000),
              blurRadius: 10,
              offset: Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: <Widget>[
            Text(
              label,
              style: const TextStyle(
                color: MatikaColors.textDark,
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
            Text(
              trailingEmoji,
              style: const TextStyle(fontSize: 22),
            ),
          ],
        ),
      ),
    );
  }
}
