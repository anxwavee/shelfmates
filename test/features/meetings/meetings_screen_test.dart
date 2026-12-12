import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shelfmates/features/meetings/data/fake_meetings_repository.dart';
import 'package:shelfmates/features/meetings/state/meetings_notifier.dart';
import 'package:shelfmates/features/meetings/ui/meetings_screen.dart';

import '../../helpers/test_app.dart';

void main() {
  testWidgets('meetings: the empty state offers to find a book',
      (tester) async {
    final meetings = MeetingsNotifier(
      FakeMeetingsRepository(seed: const [], delay: Duration.zero),
    );
    await meetings.load();
    var askedForBooks = false;
    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: meetings,
        child: MaterialApp(
          home: MeetingsScreen(onFindBook: () => askedForBooks = true),
        ),
      ),
    );
    expect(find.textContaining('No meetings yet'), findsOneWidget);
    await tester.tap(find.text('Find a book'));
    expect(askedForBooks, isTrue);
  });

  testWidgets('meetings: the seed is listed', (tester) async {
    final t = TestApp(session: testSession);
    await t.meetings.load();
    await tester.pumpWidget(
      t.wrap(MeetingsScreen(onFindBook: () {})),
    );
    expect(find.text('Pride and Prejudice'), findsOneWidget);
    expect(find.text('Done'), findsOneWidget);
  });
}
