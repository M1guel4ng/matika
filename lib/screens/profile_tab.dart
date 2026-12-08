import 'package:material_ui/material_ui.dart';
import 'package:matika/models/math_models.dart';
import 'package:matika/theme/matika_theme.dart';
import 'package:matika/widgets/matika_bird_logo.dart';

/// Pestaña de perfil del estudiante con métricas locales en memoria.
class ProfileTab extends StatelessWidget {
  const ProfileTab({
    super.key,
    required this.appState,
  });

  final MatikaAppState appState;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: MatikaColors.creamBackground,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 22, 20, 36),
        children: <Widget>[
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: MatikaColors.subtleBorder),
            ),
            child: Row(
              children: <Widget>[
                const CircleAvatar(
                  radius: 30,
                  backgroundColor: Color(0xFFB3D4FF),
                  child: Icon(
                    Icons.face_3_rounded,
                    color: Color(0xFF1E3A8A),
                    size: 36,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        appState.userName,
                        style: const TextStyle(
                          fontSize: 19,
                          fontWeight: FontWeight.w800,
                          color: MatikaColors.textDark,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Nivel ${appState.levelLabel} ${appState.levelEmoji}',
                        style: const TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w600,
                          color: MatikaColors.purpleCard,
                        ),
                      ),
                    ],
                  ),
                ),
                const MatikaBirdLogo(size: 46),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: <Widget>[
              Expanded(
                child: _ProfileStatTile(
                  title: 'Racha actual',
                  value: '${appState.streakDays} día(s) 🔥',
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _ProfileStatTile(
                  title: 'XP acumulado',
                  value: '${appState.totalXp} XP',
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: <Widget>[
              Expanded(
                child: _ProfileStatTile(
                  title: 'Sesiones',
                  value: '${appState.completedSessions}',
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _ProfileStatTile(
                  title: 'Ejercicios resueltos',
                  value: '${appState.completedExerciseIds.length}',
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xFFE7F0FF),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: MatikaColors.topBarBlue),
            ),
            child: const Row(
              children: <Widget>[
                Icon(Icons.info_outline, color: MatikaColors.bottomBarBlue),
                SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Modo sin base de datos: tu progreso se guarda durante la sesión activa de la aplicación.',
                    style: TextStyle(
                      fontSize: 13,
                      color: Color(0xFF1E3A8A),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ProfileStatTile extends StatelessWidget {
  const _ProfileStatTile({
    required this.title,
    required this.value,
  });

  final String title;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: MatikaColors.subtleBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            title,
            style: const TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w600,
              color: MatikaColors.textMuted,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            value,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w900,
              color: MatikaColors.textDark,
            ),
          ),
        ],
      ),
    );
  }
}
