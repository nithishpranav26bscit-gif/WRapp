import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../theme/app_theme.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  static const _prefsKey = 'read_notifications';

  static const List<_NotificationItem> _notifications = [
    _NotificationItem(
      id: 'meeting_ward4',
      title: 'Upcoming Meeting Reminder',
      message: 'Ward 4 Water Conservation Forum starts on 12 JAN at 10:00 AM.',
      type: 'Meeting',
      timeAgo: '1h ago',
    ),
    _NotificationItem(
      id: 'task_roof_area',
      title: 'Task Deadline Approaching',
      message: 'Submit Roof Area Assessment is due on 2027-01-10.',
      type: 'Task',
      timeAgo: '3h ago',
    ),
    _NotificationItem(
      id: 'meeting_subsidy',
      title: 'Subsidy Review Reminder',
      message: 'Rainwater Subsidy Review Session is scheduled for 18 JAN at 02:00 PM.',
      type: 'Meeting',
      timeAgo: 'Yesterday',
    ),
    _NotificationItem(
      id: 'task_gutter_form',
      title: 'Pending Inspection Form',
      message: 'Verify Gutter Inspection Form is due on 2027-01-15.',
      type: 'Task',
      timeAgo: '2 days ago',
    ),
  ];

  final Set<String> _readIds = <String>{};

  @override
  void initState() {
    super.initState();
    _loadReadStatus();
  }

  Future<void> _loadReadStatus() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getStringList(_prefsKey) ?? <String>[];
    if (!mounted) return;
    setState(() {
      _readIds
        ..clear()
        ..addAll(saved);
    });
  }

  Future<void> _saveReadStatus() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_prefsKey, _readIds.toList());
  }

  Future<void> _markAsRead(String id) async {
    if (_readIds.contains(id)) return;
    setState(() => _readIds.add(id));
    await _saveReadStatus();
  }

  Future<void> _markAllRead() async {
    setState(() {
      for (final n in _notifications) {
        _readIds.add(n.id);
      }
    });
    await _saveReadStatus();
  }

  @override
  Widget build(BuildContext context) {
    final unreadCount = _notifications.where((n) => !_readIds.contains(n.id)).length;
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        title: Text(unreadCount > 0 ? 'Notifications ($unreadCount)' : 'Notifications'),
        actions: [
          if (unreadCount > 0)
            TextButton(
              onPressed: _markAllRead,
              child: const Text(
                'Mark all read',
                style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
              ),
            ),
        ],
      ),
      body: SafeArea(
        child: ListView.separated(
          padding: const EdgeInsets.all(16),
          itemCount: _notifications.length,
          separatorBuilder: (_, __) => const SizedBox(height: 10),
          itemBuilder: (context, index) {
            final item = _notifications[index];
            final isRead = _readIds.contains(item.id);
            final isMeeting = item.type == 'Meeting';

            return Card(
              color: isRead ? Colors.white : const Color(0xFFF2F7FD),
              clipBehavior: Clip.antiAlias,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
                side: BorderSide(
                  color: isRead ? AppTheme.borderColor : AppTheme.primaryBlue,
                ),
              ),
              child: InkWell(
                onTap: () => _markAsRead(item.id),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: isMeeting
                              ? const Color(0xFFE3EEF9)
                              : const Color(0xFFFFF7ED),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Icon(
                          isMeeting
                              ? Icons.event_available_outlined
                              : Icons.assignment_late_outlined,
                          color: isMeeting
                              ? AppTheme.primaryBlue
                              : const Color(0xFFD97706),
                          size: 22,
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    item.title,
                                    style: textTheme.titleSmall?.copyWith(
                                      fontWeight: isRead ? FontWeight.w600 : FontWeight.w800,
                                    ),
                                  ),
                                ),
                                if (!isRead)
                                  Container(
                                    width: 8,
                                    height: 8,
                                    decoration: const BoxDecoration(
                                      color: AppTheme.primaryBlue,
                                      shape: BoxShape.circle,
                                    ),
                                  ),
                              ],
                            ),
                            const SizedBox(height: 4),
                            Text(
                              item.message,
                              style: textTheme.bodyMedium?.copyWith(
                                color: colors.onSurfaceVariant,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              '${item.type} • ${item.timeAgo} • ${isRead ? 'Read' : 'Unread'}',
                              style: textTheme.bodySmall?.copyWith(
                                color: isRead ? colors.onSurfaceVariant : AppTheme.primaryBlue,
                                fontWeight: isRead ? FontWeight.w500 : FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _NotificationItem {
  const _NotificationItem({
    required this.id,
    required this.title,
    required this.message,
    required this.type,
    required this.timeAgo,
  });

  final String id;
  final String title;
  final String message;
  final String type;
  final String timeAgo;
}
