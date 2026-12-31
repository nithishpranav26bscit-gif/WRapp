import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../theme/app_theme.dart';

class ProgressDashboardScreen extends StatefulWidget {
  const ProgressDashboardScreen({super.key});

  @override
  State<ProgressDashboardScreen> createState() => _ProgressDashboardScreenState();
}

class _ProgressDashboardScreenState extends State<ProgressDashboardScreen> {
  int _completedTasks = 1;
  int _pendingTasks = 2;
  int _completedMilestones = 1;
  int _totalMilestones = 5;
  List<({String title, String status})> _milestones = const [
    (title: 'Citizen Account Registration', status: 'Completed'),
    (title: 'Eligibility Verification', status: 'In Progress'),
    (title: 'Document Checklist Submission', status: 'Pending'),
    (title: 'Public Meeting Attendance', status: 'Pending'),
    (title: 'Final Approval & Subsidy Release', status: 'Pending'),
  ];

  @override
  void initState() {
    super.initState();
    _loadProgress();
  }

  Future<void> _loadProgress() async {
    final prefs = await SharedPreferences.getInstance();

    int completedT = 1;
    int pendingT = 2;
    final rawTasks = prefs.getStringList('saved_tasks');
    if (rawTasks != null) {
      completedT = 0;
      pendingT = 0;
      for (final raw in rawTasks) {
        try {
          final map = jsonDecode(raw) as Map<String, dynamic>;
          if (map['completed'] == true) {
            completedT++;
          } else {
            pendingT++;
          }
        } catch (_) {}
      }
    }

    var milestoneList = List<({String title, String status})>.from(_milestones);
    final rawMilestones = prefs.getStringList('saved_milestones');
    if (rawMilestones != null) {
      final parsed = <({String title, String status})>[];
      for (final raw in rawMilestones) {
        try {
          final map = jsonDecode(raw) as Map<String, dynamic>;
          parsed.add((
            title: map['title'] as String? ?? 'Milestone',
            status: map['status'] as String? ?? 'Pending',
          ));
        } catch (_) {}
      }
      if (parsed.isNotEmpty) {
        milestoneList = parsed;
      }
    }

    final completedM = milestoneList.where((m) => m.status == 'Completed').length;

    if (!mounted) return;
    setState(() {
      _completedTasks = completedT;
      _pendingTasks = pendingT;
      _milestones = milestoneList;
      _completedMilestones = completedM;
      _totalMilestones = milestoneList.length;
    });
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
    final totalTasks = _completedTasks + _pendingTasks;
    final taskRatio = totalTasks == 0 ? 0.0 : _completedTasks / totalTasks;
    final taskPercent = (taskRatio * 100).round();

    final milestoneRatio =
        _totalMilestones == 0 ? 0.0 : _completedMilestones / _totalMilestones;
    final milestonePercent = (milestoneRatio * 100).round();

    final textTheme = Theme.of(context).textTheme;
    final colors = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Progress Dashboard')),
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: _loadProgress,
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    children: [
                      Text(
                        'Overall Task Completion',
                        style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
                      ),
                      const SizedBox(height: 18),
                      SizedBox(
                        width: 120,
                        height: 120,
                        child: Stack(
                          fit: StackFit.expand,
                          children: [
                            CircularProgressIndicator(
                              value: taskRatio,
                              strokeWidth: 10,
                              backgroundColor: const Color(0xFFE3EEF9),
                              valueColor:
                                  const AlwaysStoppedAnimation<Color>(AppTheme.primaryBlue),
                            ),
                            Center(
                              child: Text(
                                '$taskPercent%',
                                style: textTheme.headlineSmall?.copyWith(
                                  color: AppTheme.primaryBlue,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          _MiniStat(
                            label: 'Completed',
                            value: '$_completedTasks',
                            color: const Color(0xFF15803D),
                          ),
                          _MiniStat(
                            label: 'Pending',
                            value: '$_pendingTasks',
                            color: const Color(0xFFD97706),
                          ),
                          _MiniStat(
                            label: 'Total',
                            value: '$totalTasks',
                            color: AppTheme.primaryBlue,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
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
                            'Milestone Completion',
                            style: textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
                          ),
                          Text(
                            '$milestonePercent% ($_completedMilestones/$_totalMilestones)',
                            style: const TextStyle(
                              color: AppTheme.primaryBlue,
                              fontWeight: FontWeight.w700,
                              fontSize: 13,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: LinearProgressIndicator(
                          value: milestoneRatio,
                          minHeight: 8,
                          backgroundColor: const Color(0xFFE3EEF9),
                          valueColor:
                              const AlwaysStoppedAnimation<Color>(AppTheme.primaryBlue),
                        ),
                      ),
                      const SizedBox(height: 14),
                      for (var i = 0; i < _milestones.length; i++) ...[
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 6),
                          child: Row(
                            children: [
                              Icon(
                                _milestones[i].status == 'Completed'
                                    ? Icons.check_circle
                                    : Icons.radio_button_unchecked,
                                size: 18,
                                color: _statusColor(_milestones[i].status),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  _milestones[i].title,
                                  style: textTheme.bodyMedium?.copyWith(
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                              Text(
                                _milestones[i].status,
                                style: TextStyle(
                                  color: _statusColor(_milestones[i].status),
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                        ),
                        if (i < _milestones.length - 1)
                          Divider(height: 1, color: colors.outlineVariant),
                      ],
                    ],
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

class _MiniStat extends StatelessWidget {
  const _MiniStat({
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
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: color),
        ),
        Text(label, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
      ],
    );
  }
}
