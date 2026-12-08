import 'package:material_ui/material_ui.dart';

enum TopicIllustrationType {
  arithmetic,
  algebra,
  functions,
  trigonometry,
  precalculus,
  differentialCalculus,
  integralCalculus,
}

enum MathExpressionType {
  equation,
  limitFraction,
  integral,
}

enum SessionMode {
  standard,
  random,
  challenge,
  finalExam,
  byTopic,
}

class MathTopic {
  const MathTopic({
    required this.id,
    required this.title,
    required this.description,
    required this.illustration,
    required this.accentColor,
  });

  final String id;
  final String title;
  final String description;
  final TopicIllustrationType illustration;
  final Color accentColor;
}

class MathExpressionData {
  const MathExpressionData.equation(this.mainText)
      : type = MathExpressionType.equation,
        limitTarget = null,
        numerator = null,
        denominator = null,
        integrand = null;

  const MathExpressionData.limitFraction({
    required this.limitTarget,
    required this.numerator,
    required this.denominator,
  })  : type = MathExpressionType.limitFraction,
        mainText = '',
        integrand = null;

  const MathExpressionData.integral(this.integrand)
      : type = MathExpressionType.integral,
        mainText = '',
        limitTarget = null,
        numerator = null,
        denominator = null;

  final MathExpressionType type;
  final String mainText;
  final String? limitTarget;
  final String? numerator;
  final String? denominator;
  final String? integrand;
}

class MathExercise {
  const MathExercise({
    required this.id,
    required this.topicId,
    required this.topicTitle,
    required this.expression,
    required this.options,
    required this.correctIndex,
    required this.explanation,
    this.noteBanner,
    this.xpReward = 20,
  });

  final String id;
  final String topicId;
  final String topicTitle;
  final MathExpressionData expression;
  final List<String> options;
  final int correctIndex;
  final String explanation;
  final String? noteBanner;
  final int xpReward;
}

/// Estado en memoria (sin base de datos) para simular progreso, racha y nivel.
class MatikaAppState extends ChangeNotifier {
  String userName = 'Livia Vaccaro';
  int streakDays = 1;
  double levelProgress = 0.85;
  int totalXp = 170;
  int completedSessions = 0;
  final Set<String> completedExerciseIds = <String>{};

  String get levelLabel {
    if (completedSessions >= 3 || totalXp >= 350) {
      return 'AVANZADO';
    }
    if (completedSessions >= 1 || levelProgress >= 1.0) {
      return 'INTERMEDIO';
    }
    return 'PRINCIPIANTE';
  }

  String get levelEmoji {
    switch (levelLabel) {
      case 'AVANZADO':
        return '🚀';
      case 'INTERMEDIO':
        return '😎';
      default:
        return '😊';
    }
  }

  int get progressPercent => (levelProgress.clamp(0.0, 1.0) * 100).round();

  void recordSessionResult({
    required List<String> solvedIds,
    required int earnedXp,
  }) {
    completedExerciseIds.addAll(solvedIds);
    totalXp += earnedXp;
    completedSessions += 1;
    if (solvedIds.isNotEmpty) {
      streakDays += 1;
    }

    final double nextProgress = levelProgress + (earnedXp / 400.0);
    if (nextProgress >= 1.0) {
      levelProgress = (nextProgress - 1.0).clamp(0.15, 0.99);
    } else {
      levelProgress = nextProgress.clamp(0.0, 0.99);
    }
    notifyListeners();
  }
}
