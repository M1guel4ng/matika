import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:matika/data/mock_matika_data.dart';
import 'package:matika/models/math_models.dart';
import 'package:matika/providers/auth_provider.dart';
import 'package:matika/screens/challenges_tab.dart';
import 'package:matika/screens/exercise_session_screen.dart';
import 'package:matika/screens/home_tab.dart';
import 'package:matika/screens/login_screen.dart';
import 'package:matika/screens/profile_tab.dart';
import 'package:matika/screens/schedule_tab.dart';
import 'package:matika/screens/topics_tab.dart';
import 'package:matika/theme/matika_theme.dart';
import 'package:matika/widgets/matika_bird_logo.dart';
import 'package:matika/widgets/matika_bottom_nav.dart';
import 'package:matika/widgets/matika_top_bar.dart';
import 'package:matika/widgets/matika_wordmark.dart';
import 'package:matika/widgets/quick_action_menu.dart';

/// Contenedor principal con barra superior, navegación inferior y menú rápido "+".
class MainShellScreen extends ConsumerStatefulWidget {
  const MainShellScreen({super.key, required this.appState});

  final MatikaAppState appState;

  @override
  ConsumerState<MainShellScreen> createState() => _MainShellScreenState();
}

class _MainShellScreenState extends ConsumerState<MainShellScreen> {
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

  void _launchSession({required SessionMode mode, MathTopic? topic}) {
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

  void _handleLogout() {
    ref.read(authProvider.notifier).logout();
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute<void>(builder: (_) => const LoginScreen()),
      (_) => false,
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
                  ListTile(
                    leading: const Icon(Icons.event_available_outlined),
                    title: const Text('Programar sesiones'),
                    onTap: () {
                      Navigator.pop(context);
                      setState(() => _currentTab = 4);
                    },
                  ),
                  const Spacer(),
                  const Divider(),
                  ListTile(
                    leading: const Icon(
                      Icons.logout,
                      color: MatikaColors.wrongRed,
                    ),
                    title: const Text(
                      'Cerrar sesión',
                      style: TextStyle(
                        color: MatikaColors.wrongRed,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    onTap: () {
                      Navigator.pop(context);
                      _handleLogout();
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
                onStartSession: () =>
                    _launchSession(mode: SessionMode.standard),
                onStartChallenge: () =>
                    _launchSession(mode: SessionMode.challenge),
              ),
              TopicsTab(
                appState: widget.appState,
                onTopicSelected: (MathTopic topic) =>
                    _launchSession(mode: SessionMode.byTopic, topic: topic),
              ),
              ChallengesTab(
                onLaunchMode: (SessionMode mode) => _launchSession(mode: mode),
              ),
              ProfileTab(appState: widget.appState, onLogout: _handleLogout),
              const ScheduleTab(),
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
