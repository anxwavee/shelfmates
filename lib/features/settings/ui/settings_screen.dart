import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shelfmates/core/ui/confirm_dialog.dart';
import 'package:shelfmates/features/auth/state/auth_notifier.dart';
import 'package:shelfmates/features/settings/model/app_settings.dart';
import 'package:shelfmates/features/settings/state/settings_notifier.dart';
import 'package:shelfmates/features/settings/ui/about_screen.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  Future<void> _signOut(BuildContext context) async {
    final auth = context.read<AuthNotifier>();
    final confirmed = await confirmAction(
      context,
      title: 'Sign out?',
      message: 'You will need to sign in again to see your club meetings.',
      confirmLabel: 'Sign out',
    );
    if (confirmed) await auth.signOut();
  }

  @override
  Widget build(BuildContext context) {
    final email = context.select<AuthNotifier, String>(
      (a) => a.session?.email ?? '',
    );
    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        children: [
          ListTile(
            leading: const Icon(Icons.person_outline),
            title: const Text('Signed in as'),
            subtitle: Text(email),
          ),
          const Divider(),
          const _ThemePicker(),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.info_outline),
            title: const Text('About'),
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute<void>(builder: (_) => const AboutScreen()),
            ),
          ),
          ListTile(
            leading: const Icon(Icons.logout),
            title: const Text('Sign out'),
            onTap: () => _signOut(context),
          ),
        ],
      ),
    );
  }
}

class _ThemePicker extends StatelessWidget {
  const _ThemePicker();

  @override
  Widget build(BuildContext context) {
    final mode = context.select<SettingsNotifier, AppThemeMode>(
      (s) => s.settings.themeMode,
    );
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Theme', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          SegmentedButton<AppThemeMode>(
            segments: const [
              ButtonSegment(value: AppThemeMode.system, label: Text('System')),
              ButtonSegment(value: AppThemeMode.light, label: Text('Light')),
              ButtonSegment(value: AppThemeMode.dark, label: Text('Dark')),
            ],
            selected: {mode},
            onSelectionChanged: (selection) =>
                context.read<SettingsNotifier>().setThemeMode(selection.first),
          ),
        ],
      ),
    );
  }
}
