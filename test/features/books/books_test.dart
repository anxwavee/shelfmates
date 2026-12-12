import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shelfmates/core/api/api_client.dart';
import 'package:shelfmates/core/api/api_exception.dart';
import 'package:shelfmates/core/state/load_status.dart';
import 'package:shelfmates/core/storage/file_cache.dart';
import 'package:shelfmates/features/books/data/fake_books_repository.dart';
import 'package:shelfmates/features/books/data/gutendex_books_repository.dart';
import 'package:shelfmates/features/books/model/book.dart';
import 'package:shelfmates/features/books/state/books_notifier.dart';

const gutendexPage = {
  'count': 2,
  'next': 'https://gutendex.com/books/?page=2',
  'previous': null,
  'results': [
    {
      'id': 1342,
      'title': 'Pride and Prejudice',
      'authors': [
        {'name': 'Austen, Jane', 'birth_year': 1775, 'death_year': 1817},
      ],
      'subjects': ['Love stories'],
      'languages': ['en'],
      'download_count': 61200,
      'formats': {
        'image/jpeg': 'https://example.test/cover.jpg',
        'text/html; charset=utf-8': 'https://example.test/read.html',
      },
    },
    {
      'id': 1727,
      'title': 'The Odyssey',
      'authors': [
        {'name': 'Homer', 'birth_year': null, 'death_year': null},
      ],
      'formats': <String, dynamic>{},
    },
  ],
};

BooksNotifier notifierWith(FakeBooksRepository repo) =>
    BooksNotifier(repo, debounce: const Duration(milliseconds: 10));

void main() {
  group('Book.fromJson', () {
    test('reads nested authors, the cover and nullable fields', () {
      final page = jsonDecode(jsonEncode(gutendexPage)) as Map<String, dynamic>;
      final results = page['results'] as List;
      final pride = Book.fromJson(results[0] as Map<String, dynamic>);
      final odyssey = Book.fromJson(results[1] as Map<String, dynamic>);

      expect(pride.authorNames, 'Austen, Jane');
      expect(pride.authors.first.lifespan, '1775–1817');
      expect(pride.coverUrl, 'https://example.test/cover.jpg');
      expect(pride.readUrl, 'https://example.test/read.html');
      expect(odyssey.coverUrl, isNull);
      expect(odyssey.authors.first.birthYear, isNull);
      expect(odyssey.subjects, isEmpty);
    });

    test('a missing title is a BadResponseException naming the field', () {
      expect(
        () => Book.fromJson({'id': 1, 'authors': <dynamic>[]}),
        throwsA(isA<BadResponseException>()
            .having((e) => e.field, 'field', 'title')),
      );
    });
  });

  group('BooksNotifier', () {
    test('loads the first page, then appends the next one', () async {
      final books = notifierWith(FakeBooksRepository(delay: Duration.zero));
      await books.loadFirstPage();
      expect(books.status, LoadStatus.data);
      expect(books.items, hasLength(10));
      expect(books.hasMore, isTrue);

      await books.loadMore();
      expect(books.items, hasLength(20));
      expect(books.items[10].title, fakeBooks[10].title);
    });

    test('search waits for the debounce and asks the repository once',
        () async {
      final repo = FakeBooksRepository(delay: Duration.zero);
      final books = notifierWith(repo);
      await books.loadFirstPage();
      final callsBefore = repo.calls;

      books.search('a');
      books.search('au');
      books.search('austen');
      await Future<void>.delayed(const Duration(milliseconds: 50));

      expect(repo.calls - callsBefore, 1);
      expect(books.query, 'austen');
      expect(
          books.items.every((b) => b.authorNames.contains('Austen')), isTrue);
    });

    test('a search with no results is the empty state', () async {
      final books = notifierWith(FakeBooksRepository(delay: Duration.zero));
      books.search('zzzz');
      await Future<void>.delayed(const Duration(milliseconds: 50));
      expect(books.status, LoadStatus.empty);
    });

    test('a 503 is the error state and Retry recovers', () async {
      final repo = FakeBooksRepository(delay: Duration.zero)
        ..failWith = const ServerException(503);
      final books = notifierWith(repo);
      await books.loadFirstPage();
      expect(books.status, LoadStatus.error);
      expect(books.error, isA<ServerException>());

      repo.failWith = null;
      await books.loadFirstPage();
      expect(books.status, LoadStatus.data);
    });
  });

  group('GutendexBooksRepository', () {
    test('offline, the first page comes from the file cache as stale',
        () async {
      final cache = MemoryFileCache();
      var online = true;
      final api = ApiClient(
        baseUrl: 'https://gutendex.test',
        client: MockClient((_) async {
          if (!online) throw http.ClientException('offline');
          return http.Response(jsonEncode(gutendexPage), 200);
        }),
      );
      final repo = GutendexBooksRepository(api, cache);

      final fresh = await repo.fetchPage(page: 1);
      expect(fresh.isStale, isFalse);
      expect(fresh.hasMore, isTrue);

      online = false;
      final cached = await repo.fetchPage(page: 1);
      expect(cached.isStale, isTrue);
      expect(cached.savedAt, isNotNull);
      expect(cached.books.first.title, 'Pride and Prejudice');
    });

    test('offline with no cache rethrows NoConnectionException', () async {
      final api = ApiClient(
        baseUrl: 'https://gutendex.test',
        client: MockClient((_) async => throw http.ClientException('offline')),
      );
      final repo = GutendexBooksRepository(api, MemoryFileCache());
      await expectLater(
        repo.fetchPage(page: 1),
        throwsA(isA<NoConnectionException>()),
      );
    });
  });
}
