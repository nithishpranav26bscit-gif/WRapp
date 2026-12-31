import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../theme/app_theme.dart';

class DocumentsScreen extends StatefulWidget {
  const DocumentsScreen({super.key});

  @override
  State<DocumentsScreen> createState() => _DocumentsScreenState();
}

class _DocumentsScreenState extends State<DocumentsScreen> {
  static const _prefsKey = 'completed_documents';

  static const List<String> _requiredDocuments = [
    'Proof of Identity (Citizen ID)',
    'Proof of Address or Lease Agreement',
    'Recent Property Tax Receipt',
    'Roof Area Measurement Sketch',
    'Gutter & Drainage Inspection Form',
  ];

  final Set<String> _completed = <String>{};

  @override
  void initState() {
    super.initState();
    _loadProgress();
  }

  Future<void> _loadProgress() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getStringList(_prefsKey) ?? <String>[];
    if (!mounted) return;
    setState(() {
      _completed
        ..clear()
        ..addAll(saved);
    });
  }

  Future<void> _toggleDocument(String title, bool isDone) async {
    setState(() {
      if (isDone) {
        _completed.add(title);
      } else {
        _completed.remove(title);
      }
    });
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_prefsKey, _completed.toList());
  }

  @override
  Widget build(BuildContext context) {
    final total = _requiredDocuments.length;
    final completedCount = _completed.length;
    final pendingCount = total - completedCount;
    final progress = total == 0 ? 0.0 : completedCount / total;
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Required Documents')),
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
                          'Checklist Progress',
                          style: textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
                        ),
                        Text(
                          '$completedCount / $total Completed',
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
                        value: progress,
                        minHeight: 8,
                        backgroundColor: const Color(0xFFE3EEF9),
                        valueColor: const AlwaysStoppedAnimation<Color>(AppTheme.primaryBlue),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      pendingCount == 0
                          ? 'All required documents are completed.'
                          : '$pendingCount document${pendingCount == 1 ? '' : 's'} pending.',
                      style: textTheme.bodySmall?.copyWith(
                        color: pendingCount == 0
                            ? const Color(0xFF15803D)
                            : const Color(0xFFD97706),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            Card(
              child: Column(
                children: [
                  for (var i = 0; i < _requiredDocuments.length; i++) ...[
                    Builder(
                      builder: (context) {
                        final doc = _requiredDocuments[i];
                        final isDone = _completed.contains(doc);
                        return CheckboxListTile(
                          value: isDone,
                          activeColor: AppTheme.primaryBlue,
                          onChanged: (value) => _toggleDocument(doc, value ?? false),
                          title: Text(
                            doc,
                            style: TextStyle(
                              fontWeight: FontWeight.w600,
                              decoration: isDone ? TextDecoration.lineThrough : null,
                            ),
                          ),
                          subtitle: Text(
                            isDone ? 'Completed' : 'Pending',
                            style: TextStyle(
                              color: isDone
                                  ? const Color(0xFF15803D)
                                  : const Color(0xFFD97706),
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        );
                      },
                    ),
                    if (i < _requiredDocuments.length - 1)
                      Divider(height: 1, color: colors.outlineVariant),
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
