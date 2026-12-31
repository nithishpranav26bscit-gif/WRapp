import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

class EligibilityScreen extends StatelessWidget {
  const EligibilityScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Government Eligibility')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: AppTheme.primaryBlue,
                borderRadius: BorderRadius.circular(16),
              ),
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'ELIGIBILITY GUIDE',
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.9,
                    ),
                  ),
                  SizedBox(height: 8),
                  Text(
                    'Check if you qualify for municipal services & subsidies',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 19,
                      fontWeight: FontWeight.w700,
                      height: 1.3,
                    ),
                  ),
                  SizedBox(height: 6),
                  Text(
                    'Review the requirements below before submitting your application.',
                    style: TextStyle(color: Colors.white70, fontSize: 13.5),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            Text(
              'Eligibility Requirements',
              style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 10),
            const _InfoCard(
              icon: Icons.home_work_outlined,
              title: 'Local Residency',
              description: 'Applicant must reside within the municipal jurisdiction.',
            ),
            const SizedBox(height: 10),
            const _InfoCard(
              icon: Icons.roofing_outlined,
              title: 'Property Access',
              description: 'Valid ownership or long-term lease for the registered property.',
            ),
            const SizedBox(height: 10),
            const _InfoCard(
              icon: Icons.water_drop_outlined,
              title: 'Water Conservation Readiness',
              description: 'Property must meet basic rainwater harvesting or drainage guidelines.',
            ),
            const SizedBox(height: 20),
            Text(
              'Required User Qualifications',
              style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 10),
            const _InfoCard(
              icon: Icons.badge_outlined,
              title: 'Valid Citizen ID',
              description: 'Government-issued photo identification for verification.',
            ),
            const SizedBox(height: 10),
            const _InfoCard(
              icon: Icons.person_outline,
              title: 'Age Requirement',
              description: 'Applicant must be at least 18 years of age.',
            ),
            const SizedBox(height: 10),
            const _InfoCard(
              icon: Icons.receipt_long_outlined,
              title: 'Up-to-Date Records',
              description: 'Latest property tax or utility bill with no pending holds.',
            ),
            const SizedBox(height: 20),
            const Card(
              color: Color(0xFFEBF3FC),
              child: Padding(
                padding: EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.checklist_outlined, color: AppTheme.primaryBlue),
                        SizedBox(width: 8),
                        Text(
                          'Documents to Keep Ready',
                          style: TextStyle(
                            color: AppTheme.primaryBlue,
                            fontWeight: FontWeight.w700,
                            fontSize: 15,
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 10),
                    Text('• Proof of Identity (Citizen ID)'),
                    SizedBox(height: 4),
                    Text('• Proof of Address or Lease Agreement'),
                    SizedBox(height: 4),
                    Text('• Recent Utility or Property Tax Receipt'),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _InfoCard extends StatelessWidget {
  const _InfoCard({
    required this.icon,
    required this.title,
    required this.description,
  });

  final IconData icon;
  final String title;
  final String description;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: const Color(0xFFE3EEF9),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, color: AppTheme.primaryBlue, size: 22),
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
                    description,
                    style: textTheme.bodyMedium?.copyWith(color: colors.onSurfaceVariant),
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
