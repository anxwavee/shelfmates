import 'package:flutter_test/flutter_test.dart';
import 'package:shelfmates/core/api/api_exception.dart';
import 'package:shelfmates/features/books/ui/books_screen.dart';

import '../../helpers/test_app.dart';

void main() {
  group('books list', () {
    testWidgets('shows the catalogue from the fake', (tester) async {
      final t = TestApp(session: testSession);
      await t.books.loadFirstPage();
      await tester.pumpWidget(t.wrap(const BooksScreen()));
      await tester.pumpAndSettle();
      expect(find.text('Pride and Prejudice'), findsOneWidget);
    });

    testWidgets('a 503 shows the status and Retry works', (tester) async {
      final t = TestApp(session: testSession);
      t.booksRepo.failWith = const ServerException(503);
      await t.books.loadFirstPage();
      await tester.pumpWidget(t.wrap(const BooksScreen()));
      await tester.pumpAndSettle();
      expect(find.textContaining('503'), findsOneWidget);

      t.booksRepo.failWith = null;
      await tester.tap(find.text('Retry'));
      await tester.pumpAndSettle();
      expect(find.text('Pride and Prejudice'), findsOneWidget);
    });
  });
}
