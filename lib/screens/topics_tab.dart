import 'package:material_ui/material_ui.dart';
import 'package:matika/data/mock_matika_data.dart';
import 'package:matika/models/math_models.dart';
import 'package:matika/theme/matika_theme.dart';
import 'package:matika/widgets/topic_card.dart';

/// Pestaña de Temas (Aritmética básica hasta Cálculo integral).
class TopicsTab extends StatelessWidget {
  const TopicsTab({
    super.key,
    required this.appState,
    required this.onTopicSelected,
  });

  final MatikaAppState appState;
  final ValueChanged<MathTopic> onTopicSelected;

  int _completedForTopic(String topicId) {
    return MockMatikaData.allExercises
        .where((MathExercise e) =>
            e.topicId == topicId &&
            appState.completedExerciseIds.contains(e.id))
        .length;
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      color: MatikaColors.creamBackground,
      child: ListView.separated(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 36),
        itemCount: MockMatikaData.topics.length,
        separatorBuilder: (_, _) => const SizedBox(height: 14),
        itemBuilder: (BuildContext context, int index) {
          final MathTopic topic = MockMatikaData.topics[index];
          return TopicCard(
            topic: topic,
            completedCount: _completedForTopic(topic.id),
            onTap: () => onTopicSelected(topic),
          );
        },
      ),
    );
  }
}
