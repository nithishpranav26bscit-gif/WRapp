import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _notificationsEnabled = true;
  bool _meetingReminders = true;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Card(
              child: Column(
                children: [
                  SwitchListTile(
                    value: _notificationsEnabled,
                    onChanged: (value) => setState(() => _notificationsEnabled = value),
                    activeThumbColor: AppTheme.primaryBlue,
                    title: const Text('Push Notifications'),
                    subtitle: const Text('Receive updates on civic tasks and notices'),
                  ),
                  Divider(height: 1, color: colors.outlineVariant),
                  SwitchListTile(
                    value: _meetingReminders,
                    onChanged: (value) => setState(() => _meetingReminders = value),
                    activeThumbColor: AppTheme.primaryBlue,
                    title: const Text('Meeting Reminders'),
                    subtitle: const Text('Alerts before scheduled public meetings'),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Card(
              child: Column(
                children: [
                  const ListTile(
                    leading: Icon(Icons.info_outline, color: AppTheme.primaryBlue),
                    title: Text('App Version'),
                    trailing: Text('1.0.0'),
                  ),
                  Divider(height: 1, color: colors.outlineVariant),
                  const ListTile(
                    leading: Icon(Icons.privacy_tip_outlined, color: AppTheme.primaryBlue),
                    title: Text('Privacy Policy'),
                    trailing: Icon(Icons.chevron_right),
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
