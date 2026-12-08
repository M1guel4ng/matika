import 'package:material_ui/material_ui.dart';
import 'package:matika/theme/matika_theme.dart';

/// Cabecera con avatar circular y saludo personalizado del usuario.
class UserGreetingHeader extends StatelessWidget {
  const UserGreetingHeader({
    super.key,
    required this.userName,
  });

  final String userName;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        Container(
          width: 46,
          height: 46,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: const Color(0xFFB3D4FF),
            border: Border.all(color: Colors.white, width: 2),
            boxShadow: const <BoxShadow>[
              BoxShadow(
                color: Color(0x1A000000),
                blurRadius: 6,
                offset: Offset(0, 2),
              ),
            ],
          ),
          child: const Icon(
            Icons.face_3_rounded,
            color: Color(0xFF1E3A8A),
            size: 30,
          ),
        ),
        const SizedBox(width: 12),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            const Text(
              'Hola:',
              style: TextStyle(
                fontSize: 13,
                color: MatikaColors.textMuted,
                fontWeight: FontWeight.w500,
              ),
            ),
            Text(
              userName,
              style: const TextStyle(
                fontSize: 17,
                color: MatikaColors.textDark,
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

/// Tarjeta amarilla de racha diaria de sesiones.
class StreakBannerCard extends StatelessWidget {
  const StreakBannerCard({
    super.key,
    required this.streakDays,
  });

  final int streakDays;

  @override
  Widget build(BuildContext context) {
    final String dayWord = streakDays == 1 ? 'día' : 'días';
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 13),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: <Color>[
            MatikaColors.streakYellow,
            MatikaColors.streakYellowAccent,
          ],
        ),
        borderRadius: BorderRadius.circular(18),
        boxShadow: const <BoxShadow>[
          BoxShadow(
            color: Color(0x18000000),
            blurRadius: 8,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: <Widget>[
          const Text(
            'Racha de sesiones:',
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w500,
              color: MatikaColors.textDark,
            ),
          ),
          const SizedBox(width: 14),
          Text(
            '$streakDays $dayWord',
            style: const TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w800,
              color: MatikaColors.textDark,
            ),
          ),
          const SizedBox(width: 6),
          const Text('🔥', style: TextStyle(fontSize: 20)),
        ],
      ),
    );
  }
}

/// Tarjeta blanca con el nivel actual del estudiante.
class UserLevelCard extends StatelessWidget {
  const UserLevelCard({
    super.key,
    required this.levelLabel,
    required this.levelEmoji,
  });

  final String levelLabel;
  final String levelEmoji;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFDCD8C8)),
        boxShadow: const <BoxShadow>[
          BoxShadow(
            color: Color(0x14000000),
            blurRadius: 8,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: <Widget>[
          const Text(
            'Tu nivel:',
            style: TextStyle(
              fontSize: 15,
              color: MatikaColors.textDark,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(width: 14),
          Text(
            levelLabel,
            style: const TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w900,
              letterSpacing: 0.4,
              color: MatikaColors.textDark,
            ),
          ),
          const SizedBox(width: 8),
          Text(levelEmoji, style: const TextStyle(fontSize: 20)),
        ],
      ),
    );
  }
}

/// Tarjeta blanca con el contador regresivo para la próxima sesión.
class NextSessionCard extends StatelessWidget {
  const NextSessionCard({
    super.key,
    required this.formattedTime,
  });

  final String formattedTime;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFDCD8C8)),
        boxShadow: const <BoxShadow>[
          BoxShadow(
            color: Color(0x14000000),
            blurRadius: 8,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: <Widget>[
          const Text(
            'Próxima\nsesión:',
            style: TextStyle(
              fontSize: 16,
              height: 1.2,
              fontWeight: FontWeight.w800,
              color: MatikaColors.textDark,
            ),
          ),
          Text(
            formattedTime,
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w900,
              letterSpacing: 1.0,
              color: MatikaColors.textDark,
            ),
          ),
        ],
      ),
    );
  }
}

/// Tarjeta morada con porcentaje de avance al siguiente nivel y botón de inicio.
class LevelProgressCard extends StatelessWidget {
  const LevelProgressCard({
    super.key,
    required this.progress,
    required this.onStartSession,
  });

  final double progress;
  final VoidCallback onStartSession;

  @override
  Widget build(BuildContext context) {
    final int percent = (progress.clamp(0.0, 1.0) * 100).round();

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
      decoration: BoxDecoration(
        color: MatikaColors.purpleCard,
        borderRadius: BorderRadius.circular(22),
        boxShadow: const <BoxShadow>[
          BoxShadow(
            color: Color(0x285E35D6),
            blurRadius: 12,
            offset: Offset(0, 5),
          ),
        ],
      ),
      child: Row(
        children: <Widget>[
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                const Text(
                  'Porcentaje para llegar\nal siguiente nivel:',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 14,
                    height: 1.25,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 14),
                ElevatedButton(
                  onPressed: onStartSession,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: MatikaColors.textDark,
                    elevation: 0,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 22,
                      vertical: 10,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  child: const Text(
                    'Empezar\nsesión',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 14,
                      height: 1.15,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          SizedBox(
            width: 96,
            height: 96,
            child: Stack(
              alignment: Alignment.center,
              children: <Widget>[
                SizedBox(
                  width: 92,
                  height: 92,
                  child: CircularProgressIndicator(
                    value: progress.clamp(0.0, 1.0),
                    strokeWidth: 10,
                    backgroundColor: const Color(0xFF9E75EE),
                    valueColor: const AlwaysStoppedAnimation<Color>(
                      Color(0xFFEDE7FF),
                    ),
                    strokeCap: StrokeCap.round,
                  ),
                ),
                Text(
                  '$percent%',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.w900,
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

/// Tarjeta azul inferior para iniciar un nuevo desafío.
class NewChallengeCard extends StatelessWidget {
  const NewChallengeCard({
    super.key,
    required this.onStartChallenge,
  });

  final VoidCallback onStartChallenge;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
      decoration: BoxDecoration(
        color: MatikaColors.challengeBlue,
        borderRadius: BorderRadius.circular(22),
        boxShadow: const <BoxShadow>[
          BoxShadow(
            color: Color(0x281C87FF),
            blurRadius: 12,
            offset: Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        children: <Widget>[
          const Text(
            'Empezar con un nuevo desafío',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.white,
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: onStartChallenge,
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.white,
              foregroundColor: MatikaColors.textDark,
              elevation: 0,
              padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 10),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
            ),
            child: const Text(
              'VAMOS',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w900,
                letterSpacing: 0.6,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
