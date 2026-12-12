import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shelfmates/features/settings/state/settings_notifier.dart';

class OnboardingScreen extends StatelessWidget {
  const OnboardingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: ListView(
              padding: const EdgeInsets.all(24),
              shrinkWrap: true,
              children: [
                Icon(
                  Icons.auto_stories,
                  size: 64,
                  color: Theme.of(context).colorScheme.primary,
                ),
                const SizedBox(height: 16),
                Text('Welcome to Shelfmates', style: text.headlineSmall),
                const SizedBox(height: 16),
                const _Step(
                  icon: Icons.search,
                  text: 'Find a free classic from Project Gutenberg.',
                ),
                const _Step(
                  icon: Icons.event,
                  text: 'Schedule a club meeting to discuss it.',
                ),
                const _Step(
                  icon: Icons.groups,
                  text: 'Everyone knows what to read, where and when.',
                ),
                const SizedBox(height: 24),
                FilledButton(
                  onPressed: () =>
                      context.read<SettingsNotifier>().completeOnboarding(),
                  child: const Text('Get started'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Step extends StatelessWidget {
  const _Step({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Icon(icon),
      title: Text(text),
    );
  }
}
