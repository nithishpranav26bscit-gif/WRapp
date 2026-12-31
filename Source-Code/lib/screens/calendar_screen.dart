import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../theme/app_theme.dart';
import 'add_meeting_screen.dart';
import 'meeting_detail_screen.dart';

class CalendarScreen extends StatefulWidget {
  const CalendarScreen({super.key});

  @override
  State<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends State<CalendarScreen> {
  static final List<_PublicMeeting> _defaultMeetings = [
    _PublicMeeting(
      date: DateTime(2027, 1, 12),
      title: 'Ward 4 Water Conservation Forum',
      time: '10:00 AM – 11:30 AM',
      location: 'Municipal Hall, Room 204',
      tag: 'Public',
    ),
    _PublicMeeting(
      date: DateTime(2027, 1, 18),
      title: 'Rainwater Subsidy Review Session',
      time: '02:00 PM – 03:30 PM',
      location: 'Civic Center Auditorium',
      tag: 'Hearing',
    ),
    _PublicMeeting(
      date: DateTime(2027, 1, 25),
      title: 'Community Infrastructure Briefing',
      time: '11:00 AM – 12:30 PM',
      location: 'City Council Chamber',
      tag: 'Briefing',
    ),
  ];

  final List<_PublicMeeting> _meetings = List<_PublicMeeting>.from(_defaultMeetings);
  DateTime _selectedDate = DateTime(2027, 1, 12);

  @override
  void initState() {
    super.initState();
    _loadSavedMeetings();
  }

  Future<void> _loadSavedMeetings() async {
    final prefs = await SharedPreferences.getInstance();
    final rawList = prefs.getStringList('saved_meetings') ?? <String>[];
    final loaded = <_PublicMeeting>[];
    for (final raw in rawList) {
      try {
        final map = jsonDecode(raw) as Map<String, dynamic>;
        final parts = (map['date'] as String).split('-');
        final date = DateTime(
          int.parse(parts[0]),
          int.parse(parts[1]),
          int.parse(parts[2]),
        );
        loaded.add(
          _PublicMeeting(
            date: date,
            title: map['title'] as String? ?? 'Public Meeting',
            time: map['time'] as String? ?? '',
            location: map['location'] as String? ?? '',
            tag: 'Saved',
          ),
        );
      } catch (_) {}
    }
    if (!mounted) return;
    setState(() {
      _meetings
        ..clear()
        ..addAll(_defaultMeetings)
        ..addAll(loaded);
    });
  }

  Future<void> _openAddMeeting() async {
    final added = await Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(builder: (_) => const AddMeetingScreen()),
    );
    if (added == true) {
      await _loadSavedMeetings();
    }
  }

  bool _isSameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  String _monthName(int month) {
    const names = [
      'JAN', 'FEB', 'MAR', 'APR', 'MAY', 'JUN',
      'JUL', 'AUG', 'SEP', 'OCT', 'NOV', 'DEC',
    ];
    return names[month - 1];
  }

  String _formatDate(DateTime date) =>
      '${date.day} ${_monthName(date.month)} ${date.year}';

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final selectedMeetings =
        _meetings.where((m) => _isSameDay(m.date, _selectedDate)).toList();

    return Scaffold(
      appBar: AppBar(title: const Text('Public Meeting Calendar')),
      floatingActionButton: FloatingActionButton(
        onPressed: _openAddMeeting,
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
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: CalendarDatePicker(
                  initialDate: _selectedDate,
                  firstDate: DateTime(2026, 1, 1),
                  lastDate: DateTime(2028, 12, 31),
                  onDateChanged: (date) => setState(() => _selectedDate = date),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'Upcoming Meeting Dates',
              style: textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: _meetings.map((meeting) {
                final isSelected = _isSameDay(meeting.date, _selectedDate);
                return ChoiceChip(
                  selected: isSelected,
                  selectedColor: AppTheme.primaryBlue,
                  backgroundColor: const Color(0xFFE3EEF9),
                  label: Text(
                    '${meeting.date.day} ${_monthName(meeting.date.month)}',
                    style: TextStyle(
                      color: isSelected ? Colors.white : AppTheme.primaryBlue,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  onSelected: (_) => setState(() => _selectedDate = meeting.date),
                );
              }).toList(),
            ),
            const SizedBox(height: 20),
            Text(
              'Meetings on ${_formatDate(_selectedDate)}',
              style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 10),
            if (selectedMeetings.isEmpty)
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Text(
                    'No public meetings scheduled for this date. Select a highlighted date above to view details.',
                    style: textTheme.bodyMedium?.copyWith(color: colors.onSurfaceVariant),
                  ),
                ),
              )
            else
              ...selectedMeetings.map((meeting) => Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: _MeetingDetailCard(
                      day: '${meeting.date.day}',
                      month: _monthName(meeting.date.month),
                      title: meeting.title,
                      time: meeting.time,
                      location: meeting.location,
                      tag: meeting.tag,
                      onTap: () async {
                        final changed = await Navigator.of(context).push<bool>(
                          MaterialPageRoute<bool>(
                            builder: (_) => MeetingDetailScreen(
                              title: meeting.title,
                              dateText: _formatDate(meeting.date),
                              time: meeting.time,
                              location: meeting.location,
                              tag: meeting.tag,
                            ),
                          ),
                        );
                        if (changed == true) {
                          await _loadSavedMeetings();
                        }
                      },
                    ),
                  )),
          ],
        ),
      ),
    );
  }
}

class _PublicMeeting {
  const _PublicMeeting({
    required this.date,
    required this.title,
    required this.time,
    required this.location,
    required this.tag,
  });

  final DateTime date;
  final String title;
  final String time;
  final String location;
  final String tag;
}

class _MeetingDetailCard extends StatelessWidget {
  const _MeetingDetailCard({
    required this.day,
    required this.month,
    required this.title,
    required this.time,
    required this.location,
    required this.tag,
    required this.onTap,
  });

  final String day;
  final String month;
  final String title;
  final String time;
  final String location;
  final String tag;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Container(
              width: 56,
              padding: const EdgeInsets.symmetric(vertical: 10),
              decoration: BoxDecoration(
                color: const Color(0xFFE3EEF9),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Column(
                children: [
                  Text(
                    day,
                    style: const TextStyle(
                      color: AppTheme.primaryBlue,
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  Text(
                    month,
                    style: const TextStyle(
                      color: AppTheme.primaryBlue,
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
                  Text(
                    title,
                    style: textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    time,
                    style: textTheme.bodySmall?.copyWith(color: colors.onSurfaceVariant),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    location,
                    style: textTheme.bodySmall?.copyWith(color: colors.onSurfaceVariant),
                  ),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: const Color(0xFFE3EEF9),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                tag,
                style: const TextStyle(
                  color: AppTheme.primaryBlue,
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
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
