import 'package:material_ui/material_ui.dart';
import 'package:matika/data/mock_matika_data.dart';
import 'package:matika/models/math_models.dart';
import 'package:matika/theme/matika_theme.dart';

/// Agenda local para planificar sesiones sin sincronizarlas con el backend.
class ScheduleTab extends StatefulWidget {
  const ScheduleTab({super.key});

  @override
  State<ScheduleTab> createState() => _ScheduleTabState();
}

class _ScheduleTabState extends State<ScheduleTab> {
  final List<_ScheduledSession> _sessions = <_ScheduledSession>[];
  late DateTime _selectedDate;
  TimeOfDay _selectedTime = const TimeOfDay(hour: 18, minute: 0);
  String _selectedTopicId = MockMatikaData.topics.first.id;
  SessionMode _selectedMode = SessionMode.standard;
  int _nextSessionId = 0;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    final DateTime tomorrow = DateTime.now().add(const Duration(days: 1));
    _selectedDate = DateTime(tomorrow.year, tomorrow.month, tomorrow.day);
  }

  Future<void> _selectDate() async {
    final DateTime today = DateUtils.dateOnly(DateTime.now());
    final DateTime? date = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: today,
      lastDate: DateTime(today.year + 2, today.month, today.day),
      helpText: 'Selecciona una fecha',
      cancelText: 'CANCELAR',
      confirmText: 'ACEPTAR',
    );

    if (date != null && mounted) {
      setState(() {
        _selectedDate = DateUtils.dateOnly(date);
        _errorMessage = null;
      });
    }
  }

  Future<void> _selectTime() async {
    final TimeOfDay? time = await showTimePicker(
      context: context,
      initialTime: _selectedTime,
      helpText: 'Selecciona una hora',
      cancelText: 'CANCELAR',
      confirmText: 'ACEPTAR',
    );

    if (time != null && mounted) {
      setState(() {
        _selectedTime = time;
        _errorMessage = null;
      });
    }
  }

  void _scheduleSession() {
    final DateTime scheduledAt = DateTime(
      _selectedDate.year,
      _selectedDate.month,
      _selectedDate.day,
      _selectedTime.hour,
      _selectedTime.minute,
    );

    if (!scheduledAt.isAfter(DateTime.now())) {
      setState(() {
        _errorMessage = 'Selecciona una fecha y hora futuras.';
      });
      return;
    }

    final MathTopic topic = MockMatikaData.topics.firstWhere(
      (MathTopic item) => item.id == _selectedTopicId,
    );

    setState(() {
      _sessions.add(
        _ScheduledSession(
          id: _nextSessionId++,
          scheduledAt: scheduledAt,
          topicTitle: topic.title,
          mode: _selectedMode,
        ),
      );
      _sessions.sort(
        (_ScheduledSession a, _ScheduledSession b) =>
            a.scheduledAt.compareTo(b.scheduledAt),
      );
      _errorMessage = null;
    });
  }

  void _removeSession(int id) {
    setState(() {
      _sessions.removeWhere((_ScheduledSession session) => session.id == id);
    });
  }

  String _formatDate(DateTime date) {
    final String day = date.day.toString().padLeft(2, '0');
    final String month = date.month.toString().padLeft(2, '0');
    return '$day/$month/${date.year}';
  }

  String _modeLabel(SessionMode mode) {
    return switch (mode) {
      SessionMode.standard => 'Práctica',
      SessionMode.challenge => 'Desafío',
      SessionMode.finalExam => 'Examen final',
      SessionMode.random => 'Ejercicio aleatorio',
      SessionMode.byTopic => 'Por tema',
    };
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      color: MatikaColors.creamBackground,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 36),
        children: <Widget>[
          Text(
            'Programar sesiones',
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
              color: MatikaColors.textDark,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'Organiza cuándo quieres practicar y el tema que vas a repasar.',
            style: TextStyle(fontSize: 14, color: MatikaColors.textMuted),
          ),
          const SizedBox(height: 8),
          const Text(
            'Agenda local: no se sincroniza con el servidor ni envía recordatorios.',
            style: TextStyle(fontSize: 12, color: MatikaColors.textMuted),
          ),
          const SizedBox(height: 18),
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: MatikaColors.subtleBorder),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                DropdownButtonFormField<String>(
                  initialValue: _selectedTopicId,
                  decoration: const InputDecoration(
                    labelText: 'Tema',
                    border: OutlineInputBorder(),
                  ),
                  items: MockMatikaData.topics
                      .map(
                        (MathTopic topic) => DropdownMenuItem<String>(
                          value: topic.id,
                          child: Text(topic.title),
                        ),
                      )
                      .toList(),
                  onChanged: (String? value) {
                    if (value != null) {
                      setState(() => _selectedTopicId = value);
                    }
                  },
                ),
                const SizedBox(height: 14),
                DropdownButtonFormField<SessionMode>(
                  initialValue: _selectedMode,
                  decoration: const InputDecoration(
                    labelText: 'Tipo de sesión',
                    border: OutlineInputBorder(),
                  ),
                  items:
                      const <SessionMode>[
                            SessionMode.standard,
                            SessionMode.challenge,
                            SessionMode.finalExam,
                          ]
                          .map(
                            (SessionMode mode) => DropdownMenuItem<SessionMode>(
                              value: mode,
                              child: Text(_modeLabel(mode)),
                            ),
                          )
                          .toList(),
                  onChanged: (SessionMode? value) {
                    if (value != null) {
                      setState(() => _selectedMode = value);
                    }
                  },
                ),
                const SizedBox(height: 14),
                OutlinedButton.icon(
                  onPressed: _selectDate,
                  icon: const Icon(Icons.calendar_today_outlined),
                  label: Text('Fecha: ${_formatDate(_selectedDate)}'),
                ),
                const SizedBox(height: 8),
                OutlinedButton.icon(
                  onPressed: _selectTime,
                  icon: const Icon(Icons.schedule_outlined),
                  label: Text('Hora: ${_selectedTime.format(context)}'),
                ),
                if (_errorMessage != null) ...<Widget>[
                  const SizedBox(height: 10),
                  Text(
                    _errorMessage!,
                    style: const TextStyle(
                      color: MatikaColors.wrongRed,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
                const SizedBox(height: 14),
                SizedBox(
                  height: 48,
                  child: ElevatedButton.icon(
                    onPressed: _scheduleSession,
                    icon: const Icon(Icons.event_available_outlined),
                    label: const Text(
                      'PROGRAMAR SESIÓN',
                      style: TextStyle(fontWeight: FontWeight.w800),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: MatikaColors.primaryButtonBlue,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          Text(
            'Sesiones programadas (${_sessions.length})',
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w800,
              color: MatikaColors.textDark,
            ),
          ),
          const SizedBox(height: 10),
          if (_sessions.isEmpty)
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: MatikaColors.subtleBorder),
              ),
              child: const Text(
                'Aún no hay sesiones programadas.',
                style: TextStyle(color: MatikaColors.textMuted),
              ),
            )
          else
            ..._sessions.map(
              (_ScheduledSession session) => Card(
                color: Colors.white,
                margin: const EdgeInsets.only(bottom: 10),
                child: ListTile(
                  leading: const CircleAvatar(
                    backgroundColor: Color(0xFFDCEBFF),
                    child: Icon(
                      Icons.event_note_outlined,
                      color: MatikaColors.bottomBarBlue,
                    ),
                  ),
                  title: Text(
                    session.topicTitle,
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  subtitle: Text(
                    '${_formatDate(session.scheduledAt)} · '
                    '${TimeOfDay.fromDateTime(session.scheduledAt).format(context)}'
                    ' · ${_modeLabel(session.mode)}',
                  ),
                  trailing: IconButton(
                    tooltip: 'Eliminar sesión',
                    onPressed: () => _removeSession(session.id),
                    icon: const Icon(
                      Icons.delete_outline,
                      color: MatikaColors.wrongRed,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _ScheduledSession {
  const _ScheduledSession({
    required this.id,
    required this.scheduledAt,
    required this.topicTitle,
    required this.mode,
  });

  final int id;
  final DateTime scheduledAt;
  final String topicTitle;
  final SessionMode mode;
}
