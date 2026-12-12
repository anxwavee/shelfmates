import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shelfmates/features/auth/state/auth_notifier.dart';
import 'package:shelfmates/features/settings/model/app_settings.dart';
import 'package:shelfmates/features/settings/ui/settings_screen.dart';

import '../../helpers/test_app.dart';

void main() {
  testWidgets('settings: theme switch and confirmed sign-out', (tester) async {
    final t = TestApp(session: testSession);
    await t.init();
    await tester.pumpWidget(t.wrap(const SettingsScreen()));
    expect(find.text('anel@kbtu.kz'), findsOneWidget);

    await tester.tap(find.text('Dark'));
    await tester.pumpAndSettle();
    expect(t.settings.settings.themeMode, AppThemeMode.dark);

    await tester.tap(find.text('Sign out'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(TextButton, 'Cancel'));
    await tester.pumpAndSettle();
    expect(t.auth.status, AuthStatus.signedIn);

    await tester.tap(find.text('Sign out'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Sign out'));
    await tester.pumpAndSettle();
    expect(t.auth.status, AuthStatus.signedOut);
  });
}
