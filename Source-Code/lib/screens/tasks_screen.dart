import 'package:material_ui/material_ui.dart';

class TasksScreen extends StatefulWidget {
  const TasksScreen({super.key});

  @override
  State<TasksScreen> createState() => _TasksScreenState();
}

class _TasksScreenState extends State<TasksScreen> {
  final List<_CitizenTask> _tasks = [
    _CitizenTask('Submit Roof Area Assessment', 'Due in 3 days', false),
    _CitizenTask('Verify Gutter Inspection Form', 'Due Jan 15', false),
    _CitizenTask('Upload Property Tax Receipt', 'Due Jan 22', false),
    _CitizenTask('Citizen Profile Registration', 'Completed', true),
  ];

  @override
  Widget build(BuildContext context) {
    final pendingCount = _tasks.where((t) => !t.completed).length;
    final completedCount = _tasks.where((t) => t.completed).length;
    final colors = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Tasks')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _TaskCounter(
                      label: 'Pending',
                      value: '$pendingCount',
                      color: const Color(0xFFD97706),
                    ),
                    Container(width: 1, height: 36, color: colors.outlineVariant),
                    _TaskCounter(
                      label: 'Completed',
                      value: '$completedCount',
                      color: const Color(0xFF15803D),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            Card(
              child: Column(
                children: [
                  for (var i = 0; i < _tasks.length; i++) ...[
                    CheckboxListTile(
                      value: _tasks[i].completed,
                      onChanged: (value) {
                        setState(() {
                          _tasks[i].completed = value ?? false;
                        });
                      },
                      title: Text(
                        _tasks[i].title,
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          decoration: _tasks[i].completed ? TextDecoration.lineThrough : null,
                        ),
                      ),
                      subtitle: Text(
                        _tasks[i].completed ? 'Completed' : _tasks[i].dueText,
                        style: TextStyle(
                          color: _tasks[i].completed
                              ? const Color(0xFF15803D)
                              : const Color(0xFFD97706),
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    if (i < _tasks.length - 1) Divider(height: 1, color: colors.outlineVariant),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CitizenTask {
  _CitizenTask(this.title, this.dueText, this.completed);

  final String title;
  final String dueText;
  bool completed;
}

class _TaskCounter extends StatelessWidget {
  const _TaskCounter({
    required this.label,
    required this.value,
    required this.color,
  });

  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          value,
          style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: color),
        ),
        const SizedBox(height: 2),
        Text(label, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
      ],
    );
  }
}
