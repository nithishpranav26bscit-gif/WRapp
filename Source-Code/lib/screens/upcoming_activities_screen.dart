import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../theme/app_theme.dart';

class UpcomingActivitiesScreen extends StatefulWidget {
  const UpcomingActivitiesScreen({super.key});

  @override
  State<UpcomingActivitiesScreen> createState() => _UpcomingActivitiesScreenState();
}

class _UpcomingActivitiesScreenState extends State<UpcomingActivitiesScreen> {
  List<_ActivityItem> _activities = [];

  @override
  void initState() {
    super.initState();
    _loadActivities();
  }

  Future<void> _loadActivities() async {
    final items = <_ActivityItem>[
      _ActivityItem(
        date: DateTime(2027, 1, 10),
        title: 'Submit Roof Area Assessment',
        type: 'Task',
        detail: 'Due before ward review session',
        isImportant: true,
      ),
      _ActivityItem(
        date: DateTime(2027, 1, 12),
        title: 'Ward 4 Water Conservation Forum',
        type: 'Meeting',
        detail: '10:00 AM • Municipal Hall, Room 204',
        isImportant: true,
      ),
      _ActivityItem(
        date: DateTime(2027, 1, 15),
        title: 'Verify Gutter Inspection Form',
        type: 'Task',
        detail: 'Upload signed checklist',
        isImportant: false,
      ),
      _ActivityItem(
        date: DateTime(2027, 1, 18),
        title: 'Rainwater Subsidy Review Session',
        type: 'Meeting',
        detail: '02:00 PM • Civic Center Auditorium',
        isImportant: true,
      ),
    ];

    final prefs = await SharedPreferences.getInstance();

    final savedMeetings = prefs.getStringList('saved_meetings') ?? <String>[];
    for (final raw in savedMeetings) {
      try {
        final map = jsonDecode(raw) as Map<String, dynamic>;
        final parts = (map['date'] as String).split('-');
        final date = DateTime(int.parse(parts[0]), int.parse(parts[1]), int.parse(parts[2]));
        items.add(
          _ActivityItem(
            date: date,
            title: map['title'] as String? ?? 'Public Meeting',
            type: 'Meeting',
            detail: '${map['time'] ?? ''} • ${map['location'] ?? ''}',
            isImportant: true,
          ),
        );
      } catch (_) {}
    }

    final savedTasks = prefs.getStringList('saved_tasks') ?? <String>[];
    for (final raw in savedTasks) {
      try {
        final map = jsonDecode(raw) as Map<String, dynamic>;
        if (map['completed'] == true) continue;
        final parts = (map['dueDate'] as String).split('-');
        final date = DateTime(int.parse(parts[0]), int.parse(parts[1]), int.parse(parts[2]));
        items.add(
          _ActivityItem(
            date: date,
            title: map['title'] as String? ?? 'Task',
            type: 'Task',
            detail: 'Pending personal task',
            isImportant: false,
          ),
        );
      } catch (_) {}
    }

    items.sort((a, b) => a.date.compareTo(b.date));

    if (!mounted) return;
    setState(() => _activities = items);
  }

  String _monthName(int month) {
    const names = [
      'JAN', 'FEB', 'MAR', 'APR', 'MAY', 'JUN',
      'JUL', 'AUG', 'SEP', 'OCT', 'NOV', 'DEC',
    ];
    return names[month - 1];
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Upcoming Activities')),
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: _loadActivities,
          child: ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: _activities.length,
            separatorBuilder: (_, __) => const SizedBox(height: 10),
            itemBuilder: (context, index) {
              final item = _activities[index];
              final isMeeting = item.type == 'Meeting';

              return Card(
                color: item.isImportant ? const Color(0xFFF2F7FD) : Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                  side: BorderSide(
                    color: item.isImportant ? AppTheme.primaryBlue : AppTheme.borderColor,
                    width: item.isImportant ? 1.2 : 1,
                  ),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Row(
                    children: [
                      Container(
                        width: 54,
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        decoration: BoxDecoration(
                          color: isMeeting
                              ? const Color(0xFFE3EEF9)
                              : const Color(0xFFFFF7ED),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Column(
                          children: [
                            Text(
                              '${item.date.day}',
                              style: TextStyle(
                                color: isMeeting
                                    ? AppTheme.primaryBlue
                                    : const Color(0xFFD97706),
                                fontSize: 18,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            Text(
                              _monthName(item.date.month),
                              style: TextStyle(
                                color: isMeeting
                                    ? AppTheme.primaryBlue
                                    : const Color(0xFFD97706),
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Text(
                                  item.type.toUpperCase(),
                                  style: TextStyle(
                                    fontSize: 10.5,
                                    fontWeight: FontWeight.w700,
                                    color: isMeeting
                                        ? AppTheme.primaryBlue
                                        : const Color(0xFFD97706),
                                  ),
                                ),
                                if (item.isImportant) ...[
                                  const SizedBox(width: 8),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 6,
                                      vertical: 2,
                                    ),
                                    decoration: BoxDecoration(
                                      color: AppTheme.primaryBlue,
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    child: const Text(
                                      'IMPORTANT',
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontSize: 9,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ),
                                ],
                              ],
                            ),
                            const SizedBox(height: 4),
                            Text(
                              item.title,
                              style: textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              item.detail,
                              style: textTheme.bodySmall?.copyWith(
                                color: colors.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

class _ActivityItem {
  const _ActivityItem({
    required this.date,
    required this.title,
    required this.type,
    required this.detail,
    required this.isImportant,
  });

  final DateTime date;
  final String title;
  final String type;
  final String detail;
  final bool isImportant;
}
