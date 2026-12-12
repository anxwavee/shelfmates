import 'package:shelfmates/features/books/model/books_page.dart';

abstract interface class BooksRepository {
  Future<BooksPage> fetchPage({required int page, String query = ''});
}
