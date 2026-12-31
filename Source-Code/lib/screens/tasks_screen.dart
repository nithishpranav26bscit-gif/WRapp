import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../theme/app_theme.dart';

class TasksScreen extends StatefulWidget {
  const TasksScreen({super.key});

  @override
  State<TasksScreen> createState() => _TasksScreenState();
}

class _TasksScreenState extends State<TasksScreen> {
  static const _prefsKey = 'saved_tasks';

  static final List<_CitizenTask> _defaultTasks = [
    _CitizenTask('Submit Roof Area Assessment', '2027-01-10', false),
    _CitizenTask('Verify Gutter Inspection Form', '2027-01-15', false),
    _CitizenTask('Citizen Profile Registration', '2027-01-01', true),
  ];

  final List<_CitizenTask> _tasks = List<_CitizenTask>.from(_defaultTasks);

  @override
  void initState() {
    super.initState();
    _loadTasks();
  }

  Future<void> _loadTasks() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getStringList(_prefsKey);
    if (raw == null) return;

    final loaded = <_CitizenTask>[];
    for (final item in raw) {
      try {
        final map = jsonDecode(item) as Map<String, dynamic>;
        loaded.add(
          _CitizenTask(
            map['title'] as String? ?? 'Task',
            map['dueDate'] as String? ?? '',
            map['completed'] as bool? ?? false,
          ),
        );
      } catch (_) {}
    }

    if (!mounted) return;
    setState(() {
      _tasks
        ..clear()
        ..addAll(loaded);
    });
  }

  Future<void> _saveTasks() async {
    final prefs = await SharedPreferences.getInstance();
    final encoded = _tasks
        .map((t) => jsonEncode({
              'title': t.title,
              'dueDate': t.dueDate,
              'completed': t.completed,
            }))
        .toList();
    await prefs.setStringList(_prefsKey, encoded);
  }

  String _formatDate(DateTime date) {
    final m = date.month.toString().padLeft(2, '0');
    final d = date.day.toString().padLeft(2, '0');
    return '${date.year}-$m-$d';
  }

  Future<void> _showAddTaskDialog() async {
    final titleController = TextEditingController();
    final formKey = GlobalKey<FormState>();
    DateTime? selectedDate;

    final added = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (dialogContext, setDialogState) => AlertDialog(
          title: const Text('Add New Task'),
          content: Form(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  controller: titleController,
                  decoration: const InputDecoration(
                    labelText: 'Task Title',
                    prefixIcon: Icon(Icons.task_outlined),
                  ),
                  validator: (v) =>
                      (v?.trim().isEmpty ?? true) ? 'Please enter a task title.' : null,
                ),
                const SizedBox(height: 12),
                OutlinedButton.icon(
                  onPressed: () async {
                    final picked = await showDatePicker(
                      context: dialogContext,
                      initialDate: selectedDate ?? DateTime.now(),
                      firstDate: DateTime(2026, 1, 1),
                      lastDate: DateTime(2029, 12, 31),
                    );
                    if (picked != null) {
                      setDialogState(() => selectedDate = picked);
                    }
                  },
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size.fromHeight(44),
                    foregroundColor: AppTheme.primaryBlue,
                    side: const BorderSide(color: AppTheme.primaryBlue),
                  ),
                  icon: const Icon(Icons.calendar_today_outlined, size: 18),
                  label: Text(
                    selectedDate == null ? 'Select Due Date' : _formatDate(selectedDate!),
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () {
                if (!(formKey.currentState?.validate() ?? false)) return;
                if (selectedDate == null) {
                  ScaffoldMessenger.of(dialogContext).showSnackBar(
                    const SnackBar(content: Text('Please select a due date.')),
                  );
                  return;
                }
                _tasks.add(
                  _CitizenTask(titleController.text.trim(), _formatDate(selectedDate!), false),
                );
                Navigator.of(dialogContext).pop(true);
              },
              child: const Text('Add'),
            ),
          ],
        ),
      ),
    );

    if (added == true) {
      setState(() {});
      await _saveTasks();
    }
    titleController.dispose();
  }

  Future<void> _toggleTask(_CitizenTask task, bool completed) async {
    setState(() => task.completed = completed);
    await _saveTasks();
  }

  Widget _buildTaskSection(String heading, List<_CitizenTask> items, Color statusColor) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(heading, style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
        const SizedBox(height: 8),
        if (items.isEmpty)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Text(
                'No tasks in this section.',
                style: textTheme.bodyMedium?.copyWith(color: colors.onSurfaceVariant),
              ),
            ),
          )
        else
          Card(
            child: Column(
              children: [
                for (var i = 0; i < items.length; i++) ...[
                  CheckboxListTile(
                    value: items[i].completed,
                    activeColor: AppTheme.primaryBlue,
                    onChanged: (value) => _toggleTask(items[i], value ?? false),
                    title: Text(
                      items[i].title,
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        decoration: items[i].completed ? TextDecoration.lineThrough : null,
                      ),
                    ),
                    subtitle: Text(
                      items[i].completed ? 'Completed • ${items[i].dueDate}' : 'Due ${items[i].dueDate}',
                      style: TextStyle(
                        color: statusColor,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  if (i < items.length - 1) Divider(height: 1, color: colors.outlineVariant),
                ],
              ],
            ),
          ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final pendingTasks = _tasks.where((t) => !t.completed).toList();
    final completedTasks = _tasks.where((t) => t.completed).toList();
    final colors = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Task Planner')),
      floatingActionButton: FloatingActionButton(
        onPressed: _showAddTaskDialog,
        backgroundColor: AppTheme.primaryBlue,
        foregroundColor: Colors.white,
        child: const Icon(Icons.add),
      ),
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
                      value: '${pendingTasks.length}',
                      color: const Color(0xFFD97706),
                    ),
                    Container(width: 1, height: 36, color: colors.outlineVariant),
                    _TaskCounter(
                      label: 'Completed',
                      value: '${completedTasks.length}',
                      color: const Color(0xFF15803D),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),
            _buildTaskSection('Pending Tasks', pendingTasks, const Color(0xFFD97706)),
            const SizedBox(height: 20),
            _buildTaskSection('Completed Tasks', completedTasks, const Color(0xFF15803D)),
          ],
        ),
      ),
    );
  }
}

class _CitizenTask {
  _CitizenTask(this.title, this.dueDate, this.completed);

  final String title;
  final String dueDate;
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
