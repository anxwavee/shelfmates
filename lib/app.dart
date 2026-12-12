import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shelfmates/core/ui/state_views.dart';
import 'package:shelfmates/core/ui/theme.dart';
import 'package:shelfmates/features/auth/state/auth_notifier.dart';
import 'package:shelfmates/features/auth/ui/login_screen.dart';
import 'package:shelfmates/features/auth/ui/onboarding_screen.dart';
import 'package:shelfmates/features/books/state/books_notifier.dart';
import 'package:shelfmates/features/books/ui/books_screen.dart';
import 'package:shelfmates/features/meetings/state/meetings_notifier.dart';
import 'package:shelfmates/features/meetings/ui/meetings_screen.dart';
import 'package:shelfmates/features/settings/model/app_settings.dart';
import 'package:shelfmates/features/settings/state/settings_notifier.dart';
import 'package:shelfmates/features/settings/ui/settings_screen.dart';

class ShelfmatesApp extends StatefulWidget {
  const ShelfmatesApp({
    super.key,
    required this.auth,
    required this.settings,
    required this.books,
    required this.meetings,
  });

  final AuthNotifier auth;
  final SettingsNotifier settings;
  final BooksNotifier books;
  final MeetingsNotifier meetings;

  @override
  State<ShelfmatesApp> createState() => _ShelfmatesAppState();
}

class _ShelfmatesAppState extends State<ShelfmatesApp> {
  final _navigatorKey = GlobalKey<NavigatorState>();

  @override
  void initState() {
    super.initState();
    widget.auth.addListener(_onAuthChanged);
  }

  @override
  void dispose() {
    widget.auth.removeListener(_onAuthChanged);
    super.dispose();
  }

  void _onAuthChanged() {
    if (widget.auth.status == AuthStatus.signedOut) {
      _navigatorKey.currentState?.popUntil((route) => route.isFirst);
    }
  }

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: widget.auth),
        ChangeNotifierProvider.value(value: widget.settings),
        ChangeNotifierProvider.value(value: widget.books),
        ChangeNotifierProvider.value(value: widget.meetings),
      ],
      child: Builder(
        builder: (context) {
          final mode = context.select<SettingsNotifier, AppThemeMode>(
            (s) => s.settings.themeMode,
          );
          return MaterialApp(
            navigatorKey: _navigatorKey,
            title: 'Shelfmates',
            debugShowCheckedModeBanner: false,
            theme: buildTheme(Brightness.light),
            darkTheme: buildTheme(Brightness.dark),
            themeMode: ThemeMode.values.byName(mode.name),
            home: const AuthGate(),
          );
        },
      ),
    );
  }
}

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    final status = context.select<AuthNotifier, AuthStatus>((a) => a.status);
    final onboardingSeen = context.select<SettingsNotifier, bool>(
      (s) => s.settings.onboardingSeen,
    );
    return switch (status) {
      AuthStatus.unknown => const Scaffold(body: LoadingView()),
      AuthStatus.signedIn => const HomeShell(),
      AuthStatus.signedOut =>
        onboardingSeen ? const LoginScreen() : const OnboardingScreen(),
    };
  }
}

class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _index = 0;

  static const _destinations = [
    (icon: Icons.menu_book, label: 'Books'),
    (icon: Icons.event, label: 'Meetings'),
    (icon: Icons.settings, label: 'Settings'),
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<BooksNotifier>().loadFirstPage();
      context.read<MeetingsNotifier>().load();
    });
  }

  void _select(int index) => setState(() => _index = index);

  @override
  Widget build(BuildContext context) {
    final pages = IndexedStack(
      index: _index,
      children: [
        const BooksScreen(),
        MeetingsScreen(onFindBook: () => _select(0)),
        const SettingsScreen(),
      ],
    );
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth >= 600) {
          return Scaffold(
            body: Row(
              children: [
                NavigationRail(
                  selectedIndex: _index,
                  onDestinationSelected: _select,
                  labelType: NavigationRailLabelType.all,
                  destinations: [
                    for (final d in _destinations)
                      NavigationRailDestination(
                        icon: Icon(d.icon),
                        label: Text(d.label),
                      ),
                  ],
                ),
                const VerticalDivider(width: 1),
                Expanded(child: pages),
              ],
            ),
          );
        }
        return Scaffold(
          body: pages,
          bottomNavigationBar: NavigationBar(
            selectedIndex: _index,
            onDestinationSelected: _select,
            destinations: [
              for (final d in _destinations)
                NavigationDestination(icon: Icon(d.icon), label: d.label),
            ],
          ),
        );
      },
    );
  }
}
