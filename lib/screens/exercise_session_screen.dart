import 'package:material_ui/material_ui.dart';
import 'package:matika/models/math_models.dart';
import 'package:matika/theme/matika_theme.dart';
import 'package:matika/widgets/duolingo_feedback_banner.dart';
import 'package:matika/widgets/exercise_option_button.dart';
import 'package:matika/widgets/math_expression_card.dart';
import 'package:matika/widgets/matika_bird_logo.dart';

/// Flujo interactivo estilo Duolingo para resolver una serie de ejercicios.
class ExerciseSessionScreen extends StatefulWidget {
  const ExerciseSessionScreen({
    super.key,
    required this.exercises,
    required this.appState,
    this.sessionTitle,
  });

  final List<MathExercise> exercises;
  final MatikaAppState appState;
  final String? sessionTitle;

  @override
  State<ExerciseSessionScreen> createState() => _ExerciseSessionScreenState();
}

class _ExerciseSessionScreenState extends State<ExerciseSessionScreen> {
  int _currentIndex = 0;
  int? _selectedOption;
  bool _checked = false;
  bool _finished = false;
  int _lives = 3;
  int _correctCount = 0;
  int _earnedXp = 0;
  final List<String> _solvedIds = <String>[];

  MathExercise get _currentExercise => widget.exercises[_currentIndex];

  void _onSelectOption(int index) {
    if (_checked) {
      return;
    }
    setState(() {
      _selectedOption = index;
    });
  }

  void _onCheckAnswer() {
    if (_selectedOption == null || _checked) {
      return;
    }
    final bool isCorrect = _selectedOption == _currentExercise.correctIndex;
    setState(() {
      _checked = true;
      if (isCorrect) {
        _correctCount += 1;
        _earnedXp += _currentExercise.xpReward;
        _solvedIds.add(_currentExercise.id);
      } else {
        _lives = (_lives - 1).clamp(0, 3);
      }
    });
  }

  void _onContinue() {
    if (_currentIndex + 1 < widget.exercises.length) {
      setState(() {
        _currentIndex += 1;
        _selectedOption = null;
        _checked = false;
      });
    } else {
      widget.appState.recordSessionResult(
        solvedIds: _solvedIds,
        earnedXp: _earnedXp,
      );
      setState(() {
        _finished = true;
      });
    }
  }

  Future<void> _confirmExit() async {
    if (_finished || (_currentIndex == 0 && !_checked)) {
      if (mounted) {
        Navigator.of(context).pop();
      }
      return;
    }

    final bool? shouldExit = await showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: const Text('¿Salir de la sesión?'),
          content: const Text(
            'Si sales ahora perderás el progreso de esta ronda.',
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('Seguir practicando'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              style: FilledButton.styleFrom(
                backgroundColor: MatikaColors.wrongRed,
              ),
              child: const Text('Salir'),
            ),
          ],
        );
      },
    );

    if (shouldExit == true && mounted) {
      Navigator.of(context).pop();
    }
  }

  OptionVisualState _stateForOption(int index) {
    if (!_checked) {
      return _selectedOption == index
          ? OptionVisualState.selected
          : OptionVisualState.idle;
    }
    if (index == _currentExercise.correctIndex) {
      return OptionVisualState.correct;
    }
    if (index == _selectedOption) {
      return OptionVisualState.incorrect;
    }
    return OptionVisualState.idle;
  }

  @override
  Widget build(BuildContext context) {
    if (_finished) {
      return _SessionSummaryView(
        totalExercises: widget.exercises.length,
        correctCount: _correctCount,
        earnedXp: _earnedXp,
        appState: widget.appState,
        onDone: () => Navigator.of(context).pop(),
      );
    }

    final double progress = (_currentIndex + (_checked ? 1 : 0)) /
        widget.exercises.length.clamp(1, 100);
    final bool isLast = _currentIndex + 1 == widget.exercises.length;
    final bool isCurrentCorrect =
        _checked && _selectedOption == _currentExercise.correctIndex;

    return Scaffold(
      backgroundColor: MatikaColors.creamBackground,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: <Widget>[
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 12, 8),
              child: Row(
                children: <Widget>[
                  const MatikaBirdLogo(size: 38),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        ClipRRect(
                          borderRadius: BorderRadius.circular(10),
                          child: LinearProgressIndicator(
                            value: progress.clamp(0.08, 1.0),
                            minHeight: 11,
                            backgroundColor: const Color(0xFFD6D1BD),
                            valueColor: const AlwaysStoppedAnimation<Color>(
                              MatikaColors.correctGreen,
                            ),
                          ),
                        ),
                        const SizedBox(height: 4),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: <Widget>[
                            Text(
                              widget.sessionTitle ??
                                  'Ejercicio ${_currentIndex + 1} de ${widget.exercises.length}',
                              style: const TextStyle(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w700,
                                color: MatikaColors.textMuted,
                              ),
                            ),
                            Text(
                              '❤️ $_lives',
                              style: const TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w800,
                                color: MatikaColors.wrongRed,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton(
                    onPressed: _confirmExit,
                    tooltip: 'Salir',
                    icon: const Icon(
                      Icons.exit_to_app,
                      color: MatikaColors.textDark,
                      size: 28,
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 26, vertical: 16),
                child: Column(
                  children: <Widget>[
                    Text(
                      _currentExercise.topicTitle,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 23,
                        fontWeight: FontWeight.w700,
                        color: MatikaColors.textDark,
                      ),
                    ),
                    const SizedBox(height: 18),
                    if (_currentExercise.noteBanner != null) ...<Widget>[
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: MatikaColors.noteBannerBlue,
                          borderRadius: BorderRadius.circular(6),
                          boxShadow: const <BoxShadow>[
                            BoxShadow(
                              color: Color(0x22000000),
                              blurRadius: 4,
                              offset: Offset(0, 2),
                            ),
                          ],
                        ),
                        child: Text(
                          _currentExercise.noteBanner!,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w600,
                            color: MatikaColors.textDark,
                          ),
                        ),
                      ),
                      const SizedBox(height: 20),
                    ],
                    MathExpressionCard(expression: _currentExercise.expression),
                    const SizedBox(height: 36),
                    for (int i = 0; i < _currentExercise.options.length; i++) ...<Widget>[
                      ExerciseOptionButton(
                        label: _currentExercise.options[i],
                        state: _stateForOption(i),
                        onTap: _checked ? null : () => _onSelectOption(i),
                      ),
                      if (i < _currentExercise.options.length - 1)
                        const SizedBox(height: 16),
                    ],
                  ],
                ),
              ),
            ),
            if (_checked)
              DuolingoFeedbackBanner(
                isCorrect: isCurrentCorrect,
                explanation: _currentExercise.explanation,
                xpReward: _currentExercise.xpReward,
                isLastExercise: isLast,
                onContinue: _onContinue,
              )
            else
              Padding(
                padding: EdgeInsets.fromLTRB(
                  26,
                  10,
                  26,
                  16 + MediaQuery.of(context).padding.bottom,
                ),
                child: SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _selectedOption == null ? null : _onCheckAnswer,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: MatikaColors.correctGreen,
                      disabledBackgroundColor: const Color(0xFFCBC6B2),
                      foregroundColor: Colors.white,
                      disabledForegroundColor: Colors.white70,
                      elevation: 0,
                      padding: const EdgeInsets.symmetric(vertical: 15),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    child: const Text(
                      'COMPROBAR',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 0.7,
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _SessionSummaryView extends StatelessWidget {
  const _SessionSummaryView({
    required this.totalExercises,
    required this.correctCount,
    required this.earnedXp,
    required this.appState,
    required this.onDone,
  });

  final int totalExercises;
  final int correctCount;
  final int earnedXp;
  final MatikaAppState appState;
  final VoidCallback onDone;

  @override
  Widget build(BuildContext context) {
    final int accuracy =
        totalExercises == 0 ? 0 : ((correctCount / totalExercises) * 100).round();

    return Scaffold(
      backgroundColor: MatikaColors.creamBackground,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              const MatikaBirdLogo(size: 108),
              const SizedBox(height: 16),
              const Text(
                '¡Sesión completada!',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.w900,
                  color: MatikaColors.textDark,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Respondiste correctamente $correctCount de $totalExercises ejercicios.',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 15,
                  color: MatikaColors.textMuted,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 28),
              Row(
                children: <Widget>[
                  Expanded(
                    child: _SummaryStatCard(
                      label: 'XP ganado',
                      value: '+$earnedXp',
                      color: MatikaColors.purpleCard,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _SummaryStatCard(
                      label: 'Precisión',
                      value: '$accuracy%',
                      color: MatikaColors.correctGreen,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: <Widget>[
                  Expanded(
                    child: _SummaryStatCard(
                      label: 'Racha',
                      value: '${appState.streakDays} días 🔥',
                      color: const Color(0xFFD97706),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _SummaryStatCard(
                      label: 'Nivel',
                      value: '${appState.progressPercent}%',
                      color: MatikaColors.bottomBarBlue,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 32),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: onDone,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: MatikaColors.primaryButtonBlue,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 15),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  child: const Text(
                    'VOLVER AL INICIO',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 0.6,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SummaryStatCard extends StatelessWidget {
  const _SummaryStatCard({
    required this.label,
    required this.value,
    required this.color,
  });

  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color, width: 2),
      ),
      child: Column(
        children: <Widget>[
          Text(
            label,
            style: const TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w700,
              color: MatikaColors.textMuted,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w900,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}
