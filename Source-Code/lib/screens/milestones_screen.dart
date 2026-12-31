import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../theme/app_theme.dart';

class MilestonesScreen extends StatefulWidget {
  const MilestonesScreen({super.key});

  @override
  State<MilestonesScreen> createState() => _MilestonesScreenState();
}

class _MilestonesScreenState extends State<MilestonesScreen> {
  static const _prefsKey = 'saved_milestones';

  static final List<_Milestone> _defaultMilestones = [
    _Milestone('Citizen Account Registration', '2027-01-01', 'Completed'),
    _Milestone('Eligibility Verification', '2027-01-10', 'In Progress'),
    _Milestone('Document Checklist Submission', '2027-01-18', 'Pending'),
    _Milestone('Public Meeting Attendance', '2027-01-25', 'Pending'),
    _Milestone('Final Approval & Subsidy Release', '2027-02-05', 'Pending'),
  ];

  final List<_Milestone> _milestones = List<_Milestone>.from(_defaultMilestones);

  @override
  void initState() {
    super.initState();
    _loadMilestones();
  }

  Future<void> _loadMilestones() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getStringList(_prefsKey);
    if (raw == null) return;

    final loaded = <_Milestone>[];
    for (final item in raw) {
      try {
        final map = jsonDecode(item) as Map<String, dynamic>;
        loaded.add(
          _Milestone(
            map['title'] as String? ?? 'Milestone',
            map['date'] as String? ?? '',
            map['status'] as String? ?? 'Pending',
          ),
        );
      } catch (_) {}
    }

    if (!mounted) return;
    setState(() {
      _milestones
        ..clear()
        ..addAll(loaded);
    });
  }

  Future<void> _saveMilestones() async {
    final prefs = await SharedPreferences.getInstance();
    final encoded = _milestones
        .map((m) => jsonEncode({
              'title': m.title,
              'date': m.date,
              'status': m.status,
            }))
        .toList();
    await prefs.setStringList(_prefsKey, encoded);
  }

  Future<void> _updateStatus(_Milestone milestone, String newStatus) async {
    setState(() => milestone.status = newStatus);
    await _saveMilestones();
  }

  Color _statusColor(String status) {
    switch (status) {
      case 'Completed':
        return const Color(0xFF15803D);
      case 'In Progress':
        return AppTheme.primaryBlue;
      default:
        return const Color(0xFFD97706);
    }
  }

  @override
  Widget build(BuildContext context) {
    final total = _milestones.length;
    final completedCount = _milestones.where((m) => m.status == 'Completed').length;
    final progress = total == 0 ? 0.0 : completedCount / total;
    final textTheme = Theme.of(context).textTheme;
    final colors = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Milestone Tracker')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Completed Milestones',
                          style: textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
                        ),
                        Text(
                          '$completedCount / $total',
                          style: const TextStyle(
                            color: AppTheme.primaryBlue,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: LinearProgressIndicator(
                        value: progress,
                        minHeight: 8,
                        backgroundColor: const Color(0xFFE3EEF9),
                        valueColor: const AlwaysStoppedAnimation<Color>(AppTheme.primaryBlue),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            for (final milestone in _milestones) ...[
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      Icon(
                        milestone.status == 'Completed'
                            ? Icons.check_circle
                            : milestone.status == 'In Progress'
                                ? Icons.timelapse
                                : Icons.radio_button_unchecked,
                        color: _statusColor(milestone.status),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              milestone.title,
                              style: textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Target: ${milestone.date}',
                              style: textTheme.bodySmall?.copyWith(
                                color: colors.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                      DropdownButtonHideUnderline(
                        child: DropdownButton<String>(
                          value: milestone.status,
                          style: TextStyle(
                            color: _statusColor(milestone.status),
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                          ),
                          items: const [
                            DropdownMenuItem(value: 'Pending', child: Text('Pending')),
                            DropdownMenuItem(value: 'In Progress', child: Text('In Progress')),
                            DropdownMenuItem(value: 'Completed', child: Text('Completed')),
                          ],
                          onChanged: (value) {
                            if (value != null) {
                              _updateStatus(milestone, value);
                            }
                          },
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 10),
            ],
          ],
        ),
      ),
    );
  }
}

class _Milestone {
  _Milestone(this.title, this.date, this.status);

  final String title;
  final String date;
  String status;
}
