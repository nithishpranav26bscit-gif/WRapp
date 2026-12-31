import 'package:material_ui/material_ui.dart';

class GuideScreen extends StatelessWidget {
  const GuideScreen({super.key});

  @override
  Widget build(BuildContext context) {
    const items = [
      (
        icon: Icons.filter_alt_outlined,
        title: 'Install a First-Flush Diverter',
        description: 'Discard the initial minutes of rainfall to keep leaves and dust out of your storage tank.',
      ),
      (
        icon: Icons.cleaning_services_outlined,
        title: 'Keep Roofs & Gutters Clean',
        description: 'Inspect and clear gutters before the rainy season to maximize clean water runoff.',
      ),
      (
        icon: Icons.shield_outlined,
        title: 'Seal Storage Tanks',
        description: 'Use tight covers and mesh screens on inlets to prevent mosquito breeding and contamination.',
      ),
      (
        icon: Icons.water_outlined,
        title: 'Recharge Groundwater',
        description: 'Direct overflow water into a recharge pit or soakaway to replenish local water tables.',
      ),
    ];

    return Scaffold(
      appBar: AppBar(title: const Text('Water Guide')),
      body: SafeArea(
        child: ListView.separated(
          padding: const EdgeInsets.all(16),
          itemCount: items.length,
          separatorBuilder: (_, __) => const SizedBox(height: 12),
          itemBuilder: (context, index) {
            final item = items[index];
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
                      child: Icon(item.icon, color: colors.primary, size: 22),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            item.title,
                            style: textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            item.description,
                            style: textTheme.bodyMedium?.copyWith(color: colors.onSurfaceVariant),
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
    );
  }
}
