import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';
import 'search_screen.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({
    super.key,
    required this.onCalculate,
    required this.onHistory,
    required this.onGuide,
  });

  final VoidCallback onCalculate;
  final VoidCallback onHistory;
  final VoidCallback onGuide;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        title: const Row(
          children: [
            Icon(Icons.verified_user_rounded, size: 22),
            SizedBox(width: 10),
            Text('CivicLock'),
          ],
        ),
        actions: [
          IconButton(
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(builder: (_) => const SearchScreen()),
              );
            },
            icon: const Icon(Icons.search),
            tooltip: 'Search',
          ),
          IconButton(
            onPressed: onGuide,
            icon: const Icon(Icons.help_outline),
            tooltip: 'Water Guide',
          ),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [AppTheme.primaryBlue, AppTheme.secondaryBlue],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'GOVERNMENT SERVICES DASHBOARD',
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.9,
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Welcome to CivicLock',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'Track public meetings, citizen tasks, and municipal water services in one place.',
                    style: TextStyle(color: Colors.white70, fontSize: 13.5, height: 1.4),
                  ),
                  const SizedBox(height: 16),
                  FilledButton.icon(
                    onPressed: onCalculate,
                    style: FilledButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: AppTheme.primaryBlue,
                    ),
                    icon: const Icon(Icons.calculate),
                    label: const Text('Start Water Calculation'),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            Text(
              'Task Summary',
              style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 12),
            const Row(
              children: [
                Expanded(
                  child: _StatCard(
                    label: 'Pending Tasks',
                    count: '3',
                    icon: Icons.pending_actions_outlined,
                    accentColor: Color(0xFFD97706),
                    backgroundColor: Color(0xFFFFF7ED),
                  ),
                ),
                SizedBox(width: 12),
                Expanded(
                  child: _StatCard(
                    label: 'Completed Tasks',
                    count: '8',
                    icon: Icons.task_alt_outlined,
                    accentColor: Color(0xFF15803D),
                    backgroundColor: Color(0xFFF0FDF4),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            Text(
              'Quick Navigation',
              style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _QuickNavCard(
                    icon: Icons.calculate_outlined,
                    title: 'Calculator',
                    subtitle: 'Estimate yield',
                    onTap: onCalculate,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _QuickNavCard(
                    icon: Icons.history_outlined,
                    title: 'Records',
                    subtitle: 'Saved reports',
                    onTap: onHistory,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _QuickNavCard(
                    icon: Icons.menu_book_outlined,
                    title: 'Guidelines',
                    subtitle: 'Best practices',
                    onTap: onGuide,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _QuickNavCard(
                    icon: Icons.verified_outlined,
                    title: 'Compliance',
                    subtitle: 'Local standards',
                    onTap: onGuide,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            Text(
              'Upcoming Public Meetings',
              style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 12),
            const _MeetingCard(
              day: '12',
              month: 'JAN',
              title: 'Ward 4 Water Conservation Forum',
              time: '10:00 AM – 11:30 AM',
              location: 'Municipal Hall, Room 204',
            ),
            const SizedBox(height: 10),
            const _MeetingCard(
              day: '18',
              month: 'JAN',
              title: 'Rainwater Subsidy Review Session',
              time: '02:00 PM – 03:30 PM',
              location: 'Civic Center Auditorium',
            ),
            const SizedBox(height: 20),
            Text(
              'Recent Tasks',
              style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 12),
            Card(
              child: Column(
                children: [
                  const _TaskTile(
                    title: 'Submit Roof Area Assessment',
                    dueText: 'Due in 3 days',
                    isCompleted: false,
                  ),
                  Divider(height: 1, color: colors.outlineVariant),
                  const _TaskTile(
                    title: 'Verify Gutter Inspection Form',
                    dueText: 'Due Jan 15',
                    isCompleted: false,
                  ),
                  Divider(height: 1, color: colors.outlineVariant),
                  const _TaskTile(
                    title: 'Citizen Profile Registration',
                    dueText: 'Completed',
                    isCompleted: true,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.label,
    required this.count,
    required this.icon,
    required this.accentColor,
    required this.backgroundColor,
  });

  final String label;
  final String count;
  final IconData icon;
  final Color accentColor;
  final Color backgroundColor;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: backgroundColor,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, color: accentColor, size: 22),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    count,
                    style: textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                      color: accentColor,
                    ),
                  ),
                  Text(
                    label,
                    style: textTheme.bodySmall?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _QuickNavCard extends StatelessWidget {
  const _QuickNavCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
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
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: const Color(0xFFE3EEF9),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, color: AppTheme.primaryBlue, size: 20),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text(
                      subtitle,
                      style: textTheme.bodySmall?.copyWith(color: colors.onSurfaceVariant),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MeetingCard extends StatelessWidget {
  const _MeetingCard({
    required this.day,
    required this.month,
    required this.title,
    required this.time,
    required this.location,
  });

  final String day;
  final String month;
  final String title;
  final String time;
  final String location;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            Container(
              width: 54,
              padding: const EdgeInsets.symmetric(vertical: 8),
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
                    '$time • $location',
                    style: textTheme.bodySmall?.copyWith(color: colors.onSurfaceVariant),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TaskTile extends StatelessWidget {
  const _TaskTile({
    required this.title,
    required this.dueText,
    required this.isCompleted,
  });

  final String title;
  final String dueText;
  final bool isCompleted;

  @override
  Widget build(BuildContext context) {
    final badgeColor = isCompleted ? const Color(0xFF15803D) : const Color(0xFFD97706);

    return ListTile(
      leading: Icon(
        isCompleted ? Icons.check_circle : Icons.radio_button_unchecked,
        color: badgeColor,
      ),
      title: Text(
        title,
        style: TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w600,
          decoration: isCompleted ? TextDecoration.lineThrough : null,
        ),
      ),
      trailing: Text(
        dueText,
        style: TextStyle(
          color: badgeColor,
          fontSize: 12,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}
