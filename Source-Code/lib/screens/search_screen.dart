import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../theme/app_theme.dart';
import 'documents_screen.dart';
import 'meeting_detail_screen.dart';
import 'tasks_screen.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final _searchController = TextEditingController();
  List<_SearchItem> _allItems = [];
  String _query = '';

  @override
  void initState() {
    super.initState();
    _loadSearchItems();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadSearchItems() async {
    final items = <_SearchItem>[
      const _SearchItem(
        title: 'Ward 4 Water Conservation Forum',
        subtitle: '12 JAN 2027 • 10:00 AM – 11:30 AM • Municipal Hall, Room 204',
        type: 'Meeting',
        dateText: '12 JAN 2027',
        time: '10:00 AM – 11:30 AM',
        location: 'Municipal Hall, Room 204',
      ),
      const _SearchItem(
        title: 'Rainwater Subsidy Review Session',
        subtitle: '18 JAN 2027 • 02:00 PM – 03:30 PM • Civic Center Auditorium',
        type: 'Meeting',
        dateText: '18 JAN 2027',
        time: '02:00 PM – 03:30 PM',
        location: 'Civic Center Auditorium',
      ),
      const _SearchItem(
        title: 'Community Infrastructure Briefing',
        subtitle: '25 JAN 2027 • 11:00 AM – 12:30 PM • City Council Chamber',
        type: 'Meeting',
        dateText: '25 JAN 2027',
        time: '11:00 AM – 12:30 PM',
        location: 'City Council Chamber',
      ),
      const _SearchItem(
        title: 'Submit Roof Area Assessment',
        subtitle: 'Due 2027-01-10',
        type: 'Task',
      ),
      const _SearchItem(
        title: 'Verify Gutter Inspection Form',
        subtitle: 'Due 2027-01-15',
        type: 'Task',
      ),
      const _SearchItem(
        title: 'Citizen Profile Registration',
        subtitle: 'Completed',
        type: 'Task',
      ),
      const _SearchItem(
        title: 'Proof of Identity (Citizen ID)',
        subtitle: 'Required document',
        type: 'Document',
      ),
      const _SearchItem(
        title: 'Proof of Address or Lease Agreement',
        subtitle: 'Required document',
        type: 'Document',
      ),
      const _SearchItem(
        title: 'Recent Property Tax Receipt',
        subtitle: 'Required document',
        type: 'Document',
      ),
      const _SearchItem(
        title: 'Roof Area Measurement Sketch',
        subtitle: 'Required document',
        type: 'Document',
      ),
      const _SearchItem(
        title: 'Gutter & Drainage Inspection Form',
        subtitle: 'Required document',
        type: 'Document',
      ),
    ];

    final prefs = await SharedPreferences.getInstance();

    for (final raw in prefs.getStringList('saved_meetings') ?? <String>[]) {
      try {
        final map = jsonDecode(raw) as Map<String, dynamic>;
        final date = map['date'] as String? ?? '';
        final time = map['time'] as String? ?? '';
        final location = map['location'] as String? ?? '';
        items.add(
          _SearchItem(
            title: map['title'] as String? ?? 'Public Meeting',
            subtitle: '$date • $time • $location',
            type: 'Meeting',
            dateText: date,
            time: time,
            location: location,
          ),
        );
      } catch (_) {}
    }

    for (final raw in prefs.getStringList('saved_tasks') ?? <String>[]) {
      try {
        final map = jsonDecode(raw) as Map<String, dynamic>;
        items.add(
          _SearchItem(
            title: map['title'] as String? ?? 'Task',
            subtitle: 'Due ${map['dueDate'] ?? ''}',
            type: 'Task',
          ),
        );
      } catch (_) {}
    }

    if (!mounted) return;
    setState(() => _allItems = items);
  }

  void _clearSearch() {
    _searchController.clear();
    setState(() => _query = '');
  }

  void _openItem(_SearchItem item) {
    if (item.type == 'Meeting') {
      Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => MeetingDetailScreen(
            title: item.title,
            dateText: item.dateText ?? '',
            time: item.time ?? '',
            location: item.location ?? '',
            tag: 'Meeting',
          ),
        ),
      );
    } else if (item.type == 'Task') {
      Navigator.of(context).push(
        MaterialPageRoute<void>(builder: (_) => const TasksScreen()),
      );
    } else {
      Navigator.of(context).push(
        MaterialPageRoute<void>(builder: (_) => const DocumentsScreen()),
      );
    }
  }

  IconData _iconForType(String type) {
    switch (type) {
      case 'Meeting':
        return Icons.event_outlined;
      case 'Task':
        return Icons.task_outlined;
      default:
        return Icons.description_outlined;
    }
  }

  @override
  Widget build(BuildContext context) {
    final lowerQuery = _query.trim().toLowerCase();
    final results = lowerQuery.isEmpty
        ? _allItems
        : _allItems
            .where((item) =>
                item.title.toLowerCase().contains(lowerQuery) ||
                item.subtitle.toLowerCase().contains(lowerQuery) ||
                item.type.toLowerCase().contains(lowerQuery))
            .toList();

    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Search')),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: TextField(
                controller: _searchController,
                onChanged: (value) => setState(() => _query = value),
                decoration: InputDecoration(
                  hintText: 'Search meetings, tasks, documents...',
                  prefixIcon: const Icon(Icons.search),
                  suffixIcon: _query.isNotEmpty
                      ? IconButton(
                          onPressed: _clearSearch,
                          icon: const Icon(Icons.clear),
                          tooltip: 'Clear search',
                        )
                      : null,
                ),
              ),
            ),
            Expanded(
              child: results.isEmpty
                  ? Center(
                      child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: Text(
                          'No matching results for "$_query".',
                          textAlign: TextAlign.center,
                          style: textTheme.bodyMedium?.copyWith(
                            color: colors.onSurfaceVariant,
                          ),
                        ),
                      ),
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                      itemCount: results.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 10),
                      itemBuilder: (context, index) {
                        final item = results[index];
                        return Card(
                          clipBehavior: Clip.antiAlias,
                          child: ListTile(
                            onTap: () => _openItem(item),
                            leading: Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: const Color(0xFFE3EEF9),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Icon(
                                _iconForType(item.type),
                                color: AppTheme.primaryBlue,
                                size: 20,
                              ),
                            ),
                            title: Text(
                              item.title,
                              style: const TextStyle(fontWeight: FontWeight.w600),
                            ),
                            subtitle: Text(item.subtitle),
                            trailing: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: const Color(0xFFE3EEF9),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(
                                item.type,
                                style: const TextStyle(
                                  color: AppTheme.primaryBlue,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SearchItem {
  const _SearchItem({
    required this.title,
    required this.subtitle,
    required this.type,
    this.dateText,
    this.time,
    this.location,
  });

  final String title;
  final String subtitle;
  final String type;
  final String? dateText;
  final String? time;
  final String? location;
}
