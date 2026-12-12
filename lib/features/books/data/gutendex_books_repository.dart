import 'dart:convert';

import 'package:shelfmates/core/api/api_client.dart';
import 'package:shelfmates/core/api/api_exception.dart';
import 'package:shelfmates/core/api/json_read.dart';
import 'package:shelfmates/core/storage/file_cache.dart';
import 'package:shelfmates/features/books/data/books_repository.dart';
import 'package:shelfmates/features/books/model/books_page.dart';

class GutendexBooksRepository implements BooksRepository {
  GutendexBooksRepository(this._api, this._cache);

  final ApiClient _api;
  final FileCache _cache;

  static const cacheFile = 'books_page_1.json';

  @override
  Future<BooksPage> fetchPage({required int page, String query = ''}) async {
    final cacheable = page == 1 && query.isEmpty;
    try {
      final json = await _api.get(
        '/books/',
        query: {'page': '$page', if (query.isNotEmpty) 'search': query},
      );
      final map = asJsonMap(json, 'page');
      final result = BooksPage.fromJson(map);
      if (cacheable) await _writeCache(map);
      return result;
    } on NoConnectionException {
      if (!cacheable) rethrow;
      final cached = await _readCache();
      if (cached == null) rethrow;
      return cached;
    }
  }

  Future<void> _writeCache(Map<String, dynamic> page) {
    final contents = jsonEncode({
      'savedAt': DateTime.now().toIso8601String(),
      'page': page,
    });
    return _cache.write(cacheFile, contents);
  }

  Future<BooksPage?> _readCache() async {
    final raw = await _cache.read(cacheFile);
    if (raw == null) return null;
    try {
      final decoded = asJsonMap(jsonDecode(raw), 'cache');
      return BooksPage.fromJson(
        asJsonMap(decoded['page'], 'cache.page'),
        isStale: true,
        savedAt: DateTime.tryParse('${decoded['savedAt']}'),
      );
    } on FormatException {
      return null;
    } on BadResponseException {
      return null;
    }
  }
}
