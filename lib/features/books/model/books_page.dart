import 'package:shelfmates/core/api/json_read.dart';
import 'package:shelfmates/features/books/model/book.dart';

class BooksPage {
  const BooksPage({
    required this.books,
    required this.hasMore,
    this.isStale = false,
    this.savedAt,
  });

  factory BooksPage.fromJson(
    Map<String, dynamic> json, {
    bool isStale = false,
    DateTime? savedAt,
  }) {
    return BooksPage(
      books: readObjectList(json, 'results').map(Book.fromJson).toList(),
      hasMore: json['next'] != null,
      isStale: isStale,
      savedAt: savedAt,
    );
  }

  final List<Book> books;
  final bool hasMore;

  final bool isStale;

  final DateTime? savedAt;
}
