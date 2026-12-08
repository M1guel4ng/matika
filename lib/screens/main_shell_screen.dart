import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:matika/data/mock_matika_data.dart';
import 'package:matika/models/math_models.dart';
import 'package:matika/screens/challenges_tab.dart';
import 'package:matika/screens/exercise_session_screen.dart';
import 'package:matika/screens/home_tab.dart';
import 'package:matika/screens/profile_tab.dart';
import 'package:matika/screens/topics_tab.dart';
import 'package:matika/theme/matika_theme.dart';
import 'package:matika/widgets/matika_bird_logo.dart';
import 'package:matika/widgets/matika_bottom_nav.dart';
import 'package:matika/widgets/matika_top_bar.dart';
import 'package:matika/widgets/matika_wordmark.dart';
import 'package:matika/widgets/quick_action_menu.dart';

/// Contenedor principal con barra superior, navegación inferior y menú rápido "+".
class MainShellScreen extends StatefulWidget {
  const MainShellScreen({
    super.key,
    required this.appState,
  });

  final MatikaAppState appState;

  @override
  State<MainShellScreen> createState() => _MainShellScreenState();
}

class _MainShellScreenState extends State<MainShellScreen> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  int _currentTab = 0;
  int _nextSessionSeconds = 205; // 03:25 como en el diseño inicial
  Timer? _countdownTimer;

  @override
  void initState() {
    super.initState();
    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) {
        return;
      }
      setState(() {
        if (_nextSessionSeconds > 0) {
          _nextSessionSeconds -= 1;
        } else {
          _nextSessionSeconds = 205;
        }
      });
    });
  }

  @override
  void dispose() {
    _countdownTimer?.cancel();
    super.dispose();
  }

  String get _formattedCountdown {
    final int minutes = _nextSessionSeconds ~/ 60;
    final int seconds = _nextSessionSeconds % 60;
    final String mm = minutes.toString().padLeft(2, '0');
    final String ss = seconds.toString().padLeft(2, '0');
    return '$mm:$ss';
  }

  void _launchSession({
    required SessionMode mode,
    MathTopic? topic,
  }) {
    final List<MathExercise> exercises = MockMatikaData.buildSessionExercises(
      mode: mode,
      topicId: topic?.id,
    );

    final String? title = switch (mode) {
      SessionMode.random => 'Ejercicio aleatorio',
      SessionMode.challenge => 'Nuevo desafío',
      SessionMode.finalExam => 'Examen final',
      SessionMode.byTopic => topic?.title,
      SessionMode.standard => null,
    };

    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ExerciseSessionScreen(
          exercises: exercises,
          appState: widget.appState,
          sessionTitle: title,
        ),
      ),
    );
  }

  Future<void> _openQuickMenu() async {
    final QuickActionType? selected = await showMatikaQuickActionMenu(context);
    if (!mounted || selected == null) {
      return;
    }

    switch (selected) {
      case QuickActionType.randomExercise:
        _launchSession(mode: SessionMode.random);
      case QuickActionType.discoverTopic:
        setState(() {
          _currentTab = 1;
        });
      case QuickActionType.newChallenge:
        _launchSession(mode: SessionMode.challenge);
      case QuickActionType.finalExam:
        _launchSession(mode: SessionMode.finalExam);
    }
  }

  void _showNotifications() {
    showDialog<void>(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: const Text('Notificaciones'),
          content: Text(
            '¡Hola ${widget.appState.userName}! Tienes una racha de '
            '${widget.appState.streakDays} día(s) 🔥. Completa una sesión de '
            '5 ejercicios para subir tu nivel.',
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text('Entendido'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.appState,
      builder: (BuildContext context, _) {
        return Scaffold(
          key: _scaffoldKey,
          backgroundColor: MatikaColors.homeBackground,
          appBar: MatikaTopBar(
            onMenuTap: () => _scaffoldKey.currentState?.openDrawer(),
            onNotificationsTap: _showNotifications,
          ),
          drawer: Drawer(
            child: SafeArea(
              child: Column(
                children: <Widget>[
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(20),
                    color: MatikaColors.topBarBlue,
                    child: const Row(
                      children: <Widget>[
                        MatikaBirdLogo(size: 48),
                        SizedBox(width: 12),
                        MatikaWordmark(fontSize: 28, strokeWidth: 4),
                      ],
                    ),
                  ),
                  ListTile(
                    leading: const Icon(Icons.home_outlined),
                    title: const Text('Inicio'),
                    onTap: () {
                      Navigator.pop(context);
                      setState(() => _currentTab = 0);
                    },
                  ),
                  ListTile(
                    leading: const Icon(Icons.menu_book_outlined),
                    title: const Text('Descubrir temas'),
                    onTap: () {
                      Navigator.pop(context);
                      setState(() => _currentTab = 1);
                    },
                  ),
                  ListTile(
                    leading: const Icon(Icons.shuffle),
                    title: const Text('Ejercicio aleatorio'),
                    onTap: () {
                      Navigator.pop(context);
                      _launchSession(mode: SessionMode.random);
                    },
                  ),
                  ListTile(
                    leading: const Icon(Icons.flag_outlined),
                    title: const Text('Nuevo desafío'),
                    onTap: () {
                      Navigator.pop(context);
                      _launchSession(mode: SessionMode.challenge);
                    },
                  ),
                  ListTile(
                    leading: const Icon(Icons.quiz_outlined),
                    title: const Text('Dar examen final'),
                    onTap: () {
                      Navigator.pop(context);
                      _launchSession(mode: SessionMode.finalExam);
                    },
                  ),
                ],
              ),
            ),
          ),
          body: IndexedStack(
            index: _currentTab,
            children: <Widget>[
              HomeTab(
                appState: widget.appState,
                formattedNextSession: _formattedCountdown,
                onStartSession: () => _launchSession(mode: SessionMode.standard),
                onStartChallenge: () =>
                    _launchSession(mode: SessionMode.challenge),
              ),
              TopicsTab(
                appState: widget.appState,
                onTopicSelected: (MathTopic topic) => _launchSession(
                  mode: SessionMode.byTopic,
                  topic: topic,
                ),
              ),
              ChallengesTab(
                onLaunchMode: (SessionMode mode) => _launchSession(mode: mode),
              ),
              ProfileTab(appState: widget.appState),
            ],
          ),
          bottomNavigationBar: MatikaBottomNavBar(
            currentIndex: _currentTab,
            onTabSelected: (int index) => setState(() => _currentTab = index),
            onCenterFabPressed: _openQuickMenu,
          ),
        );
      },
    );
  }
}
