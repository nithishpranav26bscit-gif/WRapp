import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../theme/app_theme.dart';
import 'login_screen.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _notificationsEnabled = true;
  bool _meetingReminders = true;
  bool _darkMode = false;

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    if (!mounted) return;
    setState(() {
      _notificationsEnabled = prefs.getBool('notifications_enabled') ?? true;
      _meetingReminders = prefs.getBool('meeting_reminders') ?? true;
      _darkMode = prefs.getBool('dark_mode') ?? false;
    });
  }

  Future<void> _setBool(String key, bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(key, value);
  }

  void _showPrivacyDialog() {
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Privacy Information'),
        content: const Text(
          'CivicLock stores your profile details, tasks, meetings, and checklist progress locally on your device using secure app storage. No personal data is shared with third parties.',
        ),
        actions: [
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  Future<void> _clearLocalData() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Clear Local Data'),
        content: const Text(
          'This will remove saved meetings, tasks, milestones, and checklist progress from this device.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            style: FilledButton.styleFrom(backgroundColor: const Color(0xFFB91C1C)),
            child: const Text('Clear'),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('saved_meetings');
    await prefs.remove('saved_tasks');
    await prefs.remove('saved_milestones');
    await prefs.remove('completed_documents');
    await prefs.remove('read_notifications');

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Local app data cleared.')),
    );
  }

  void _signOut() {
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(builder: (_) => const LoginScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text(
              'Preferences',
              style: textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 8),
            Card(
              child: Column(
                children: [
                  SwitchListTile(
                    value: _darkMode,
                    onChanged: (value) {
                      setState(() => _darkMode = value);
                      _setBool('dark_mode', value);
                    },
                    activeThumbColor: AppTheme.primaryBlue,
                    title: const Text('Dark Mode'),
                    subtitle: const Text('Save preferred appearance setting'),
                  ),
                  Divider(height: 1, color: colors.outlineVariant),
                  SwitchListTile(
                    value: _notificationsEnabled,
                    onChanged: (value) {
                      setState(() => _notificationsEnabled = value);
                      _setBool('notifications_enabled', value);
                    },
                    activeThumbColor: AppTheme.primaryBlue,
                    title: const Text('Push Notifications'),
                    subtitle: const Text('Receive updates on civic tasks and notices'),
                  ),
                  Divider(height: 1, color: colors.outlineVariant),
                  SwitchListTile(
                    value: _meetingReminders,
                    onChanged: (value) {
                      setState(() => _meetingReminders = value);
                      _setBool('meeting_reminders', value);
                    },
                    activeThumbColor: AppTheme.primaryBlue,
                    title: const Text('Meeting Reminders'),
                    subtitle: const Text('Alerts before scheduled public meetings'),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            Text(
              'Privacy & About',
              style: textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 8),
            Card(
              child: Column(
                children: [
                  ListTile(
                    leading: const Icon(Icons.privacy_tip_outlined, color: AppTheme.primaryBlue),
                    title: const Text('Privacy Information'),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: _showPrivacyDialog,
                  ),
                  Divider(height: 1, color: colors.outlineVariant),
                  const ListTile(
                    leading: Icon(Icons.info_outline, color: AppTheme.primaryBlue),
                    title: Text('App Version'),
                    trailing: Text('1.0.0'),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            Text(
              'Account Management',
              style: textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 8),
            Card(
              child: Column(
                children: [
                  ListTile(
                    leading: const Icon(Icons.delete_outline, color: Color(0xFFB91C1C)),
                    title: const Text('Clear Local Data'),
                    subtitle: const Text('Remove saved meetings, tasks, and progress'),
                    onTap: _clearLocalData,
                  ),
                  Divider(height: 1, color: colors.outlineVariant),
                  ListTile(
                    leading: const Icon(Icons.logout, color: AppTheme.primaryBlue),
                    title: const Text('Sign Out'),
                    onTap: _signOut,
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
