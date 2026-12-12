import 'package:flutter_test/flutter_test.dart';
import 'package:shelfmates/app.dart';
import 'package:shelfmates/features/auth/ui/login_screen.dart';

import 'helpers/test_app.dart';

void main() {
  group('auth gate', () {
    testWidgets('no token → the login screen', (tester) async {
      final t = TestApp();
      await t.init();
      await tester.pumpWidget(t.app());
      await tester.pumpAndSettle();
      expect(find.byType(LoginScreen), findsOneWidget);
      expect(find.byType(HomeShell), findsNothing);
    });

    testWidgets('saved token → the app, sign-out → back to login',
        (tester) async {
      final t = TestApp(session: testSession);
      await t.init();
      await tester.pumpWidget(t.app());
      await tester.pumpAndSettle();
      expect(find.byType(HomeShell), findsOneWidget);
      expect(find.text('Pride and Prejudice'), findsWidgets);

      await t.auth.signOut();
      await tester.pumpAndSettle();
      expect(find.byType(LoginScreen), findsOneWidget);
    });

    testWidgets('first launch → onboarding', (tester) async {
      final t = TestApp(onboardingSeen: false);
      await t.init();
      await tester.pumpWidget(t.app());
      await tester.pumpAndSettle();
      expect(find.text('Get started'), findsOneWidget);
      await tester.tap(find.text('Get started'));
      await tester.pumpAndSettle();
      expect(find.byType(LoginScreen), findsOneWidget);
    });
  });
}
