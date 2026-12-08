import 'package:material_ui/material_ui.dart';
import 'package:matika/models/math_models.dart';
import 'package:matika/widgets/dashboard_cards.dart';

/// Pestaña principal (Inicio) con resumen del estudiante y accesos a sesiones.
class HomeTab extends StatelessWidget {
  const HomeTab({
    super.key,
    required this.appState,
    required this.formattedNextSession,
    required this.onStartSession,
    required this.onStartChallenge,
  });

  final MatikaAppState appState;
  final String formattedNextSession;
  final VoidCallback onStartSession;
  final VoidCallback onStartChallenge;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
      children: <Widget>[
        UserGreetingHeader(userName: appState.userName),
        const SizedBox(height: 16),
        StreakBannerCard(streakDays: appState.streakDays),
        const SizedBox(height: 14),
        UserLevelCard(
          levelLabel: appState.levelLabel,
          levelEmoji: appState.levelEmoji,
        ),
        const SizedBox(height: 14),
        NextSessionCard(formattedTime: formattedNextSession),
        const SizedBox(height: 14),
        LevelProgressCard(
          progress: appState.levelProgress,
          onStartSession: onStartSession,
        ),
        const SizedBox(height: 14),
        NewChallengeCard(onStartChallenge: onStartChallenge),
      ],
    );
  }
}
