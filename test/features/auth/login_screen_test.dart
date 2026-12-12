import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shelfmates/features/auth/state/auth_notifier.dart';
import 'package:shelfmates/features/auth/ui/login_screen.dart';

import '../../helpers/test_app.dart';

void main() {
  testWidgets('login validates beside the field, then signs in',
      (tester) async {
    final t = TestApp();
    await t.init();
    await tester.pumpWidget(t.wrap(const LoginScreen()));

    await tester.tap(find.text('Sign in'));
    await tester.pump();
    expect(find.text('Enter your email'), findsOneWidget);
    expect(find.text('At least 6 characters'), findsOneWidget);

    await tester.enterText(find.byType(TextFormField).at(0), 'anel@kbtu.kz');
    await tester.enterText(find.byType(TextFormField).at(1), 'secret1');
    await tester.tap(find.text('Sign in'));
    await tester.pumpAndSettle();
    expect(t.auth.status, AuthStatus.signedIn);
  });
}
