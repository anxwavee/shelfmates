import 'package:flutter/material.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:shelfmates/core/config/env.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  static String _host(String url) => Uri.parse(url).host;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('About')),
      body: FutureBuilder<PackageInfo>(
        future: PackageInfo.fromPlatform(),
        builder: (context, snapshot) {
          final info = snapshot.data;
          final version = info == null
              ? '…'
              : '${info.version} (build ${info.buildNumber})';
          return ListView(
            children: [
              const ListTile(
                leading: Icon(Icons.auto_stories),
                title: Text('Shelfmates'),
                subtitle: Text(
                  'Pick a free classic, schedule the club meeting.',
                ),
              ),
              _Row(label: 'Version', value: version),
              const _Row(
                  label: 'Mode', value: Env.useFakes ? 'fakes' : 'real API'),
              const _Row(label: 'Environment', value: Env.name),
              _Row(
                label: 'Catalogue host',
                value:
                    Env.useFakes ? 'in-memory fake' : _host(Env.booksBaseUrl),
              ),
              _Row(
                label: 'Meetings host',
                value: Env.useFakes
                    ? 'in-memory fake'
                    : _host(Env.meetingsBaseUrl),
              ),
              const _Row(
                label: 'Books data',
                value: 'Project Gutenberg via gutendex.com',
              ),
            ],
          );
        },
      ),
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return ListTile(title: Text(label), subtitle: Text(value));
  }
}
