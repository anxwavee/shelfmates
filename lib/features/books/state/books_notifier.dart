import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:shelfmates/core/api/api_exception.dart';
import 'package:shelfmates/core/state/load_status.dart';
import 'package:shelfmates/features/books/data/books_repository.dart';
import 'package:shelfmates/features/books/model/book.dart';

class BooksNotifier extends ChangeNotifier {
  BooksNotifier(
    this._repository, {
    this.debounce = const Duration(milliseconds: 400),
  });

  final BooksRepository _repository;
  final Duration debounce;

  List<Book> _items = const [];
  List<Book> get items => _items;

  LoadStatus status = LoadStatus.loading;
  ApiException? error;
  ApiException? loadMoreError;
  bool isLoadingMore = false;
  bool hasMore = false;
  bool isStale = false;
  DateTime? cacheSavedAt;
  String query = '';

  int _page = 1;
  int _generation = 0;
  Timer? _debounceTimer;
  bool _disposed = false;

  bool _isOutdated(int generation) => generation != _generation || _disposed;

  Future<void> loadFirstPage() async {
    final generation = ++_generation;
    status = LoadStatus.loading;
    error = null;
    loadMoreError = null;
    isLoadingMore = false;
    notifyListeners();
    try {
      final page = await _repository.fetchPage(page: 1, query: query);
      if (_isOutdated(generation)) return;
      _page = 1;
      _items = page.books;
      hasMore = page.hasMore;
      isStale = page.isStale;
      cacheSavedAt = page.savedAt;
      status = _items.isEmpty ? LoadStatus.empty : LoadStatus.data;
    } on ApiException catch (e) {
      if (_isOutdated(generation)) return;
      error = e;
      status = LoadStatus.error;
    }
    notifyListeners();
  }

  Future<void> loadMore() async {
    if (isLoadingMore || !hasMore || isStale) return;
    if (status != LoadStatus.data) return;
    final generation = _generation;
    isLoadingMore = true;
    loadMoreError = null;
    notifyListeners();
    try {
      final page = await _repository.fetchPage(page: _page + 1, query: query);
      if (_isOutdated(generation)) return;
      _page++;
      _items = [..._items, ...page.books];
      hasMore = page.hasMore;
    } on ApiException catch (e) {
      if (_isOutdated(generation)) return;
      loadMoreError = e;
    }
    isLoadingMore = false;
    notifyListeners();
  }

  void search(String text) {
    _debounceTimer?.cancel();
    _debounceTimer = Timer(debounce, () {
      final trimmed = text.trim();
      if (trimmed == query) return;
      query = trimmed;
      loadFirstPage();
    });
  }

  void clearSearch() {
    _debounceTimer?.cancel();
    if (query.isEmpty) return;
    query = '';
    loadFirstPage();
  }

  @override
  void dispose() {
    _disposed = true;
    _debounceTimer?.cancel();
    super.dispose();
  }
}
