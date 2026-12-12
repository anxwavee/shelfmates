import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shelfmates/core/api/api_exception.dart';
import 'package:shelfmates/core/state/load_status.dart';
import 'package:shelfmates/core/ui/error_message.dart';
import 'package:shelfmates/core/ui/state_views.dart';
import 'package:shelfmates/features/books/model/book.dart';
import 'package:shelfmates/features/books/state/books_notifier.dart';
import 'package:shelfmates/features/books/ui/book_cover.dart';
import 'package:shelfmates/features/books/ui/book_detail_screen.dart';

class BooksScreen extends StatefulWidget {
  const BooksScreen({super.key});

  @override
  State<BooksScreen> createState() => _BooksScreenState();
}

class _BooksScreenState extends State<BooksScreen> {
  final _search = TextEditingController();

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  void _clearSearch() {
    _search.clear();
    context.read<BooksNotifier>().clearSearch();
  }

  @override
  Widget build(BuildContext context) {
    final isStale = context.select<BooksNotifier, bool>((b) => b.isStale);
    return Scaffold(
      appBar: AppBar(title: const Text('Find a book')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
            child: TextField(
              controller: _search,
              onChanged: (text) => context.read<BooksNotifier>().search(text),
              textInputAction: TextInputAction.search,
              decoration: InputDecoration(
                hintText: 'Search by title or author',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: IconButton(
                  tooltip: 'Clear search',
                  icon: const Icon(Icons.clear),
                  onPressed: _clearSearch,
                ),
              ),
            ),
          ),
          if (isStale)
            StaleBanner(
              onRetry: () => context.read<BooksNotifier>().loadFirstPage(),
            ),
          Expanded(child: _BooksBody(onClearSearch: _clearSearch)),
        ],
      ),
    );
  }
}

class _BooksBody extends StatelessWidget {
  const _BooksBody({required this.onClearSearch});

  final VoidCallback onClearSearch;

  @override
  Widget build(BuildContext context) {
    final books = context.watch<BooksNotifier>();
    final searching = books.query.isNotEmpty;
    return switch (books.status) {
      LoadStatus.loading => const LoadingView(),
      LoadStatus.error => ErrorView(
          error: books.error ?? const NoConnectionException(),
          onRetry: books.loadFirstPage,
        ),
      LoadStatus.empty => EmptyView(
          icon: Icons.search_off,
          message: searching
              ? 'No books match "${books.query}".'
              : 'The catalogue is empty right now.',
          actionLabel: searching ? 'Clear search' : 'Reload',
          onAction: searching ? onClearSearch : books.loadFirstPage,
        ),
      LoadStatus.data => const _BooksList(),
    };
  }
}

class _BooksList extends StatefulWidget {
  const _BooksList();

  @override
  State<_BooksList> createState() => _BooksListState();
}

class _BooksListState extends State<_BooksList> {
  final _scroll = ScrollController();

  @override
  void initState() {
    super.initState();
    _scroll.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  void _onScroll() {
    final position = _scroll.position;
    if (position.pixels > position.maxScrollExtent - 400) {
      context.read<BooksNotifier>().loadMore();
    }
  }

  @override
  Widget build(BuildContext context) {
    final items = context.select<BooksNotifier, List<Book>>((b) => b.items);
    final count = items.length + 1;
    Widget itemAt(BuildContext context, int index) => index == items.length
        ? const _ListFooter()
        : BookTile(book: items[index]);

    return RefreshIndicator(
      onRefresh: () => context.read<BooksNotifier>().loadFirstPage(),
      child: LayoutBuilder(
        builder: (context, constraints) {
          if (constraints.maxWidth < 600) {
            return ListView.builder(
              controller: _scroll,
              itemCount: count,
              itemBuilder: itemAt,
            );
          }
          return GridView.builder(
            controller: _scroll,
            padding: const EdgeInsets.all(8),
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: (constraints.maxWidth / 320).floor(),
              mainAxisExtent: MediaQuery.textScalerOf(context).scale(120),
            ),
            itemCount: count,
            itemBuilder: itemAt,
          );
        },
      ),
    );
  }
}

class _ListFooter extends StatelessWidget {
  const _ListFooter();

  @override
  Widget build(BuildContext context) {
    final books = context.watch<BooksNotifier>();
    final loadMoreError = books.loadMoreError;
    final Widget child;
    if (books.isLoadingMore) {
      child = const CircularProgressIndicator();
    } else if (loadMoreError != null) {
      child = TextButton.icon(
        onPressed: books.loadMore,
        icon: const Icon(Icons.refresh),
        label: Text('${errorMessage(loadMoreError)} Tap to try again.'),
      );
    } else if (books.hasMore) {
      child =
          TextButton(onPressed: books.loadMore, child: const Text('Load more'));
    } else {
      child = Text(
        books.isStale ? 'Go online to see more.' : "That's all.",
        style: Theme.of(context).textTheme.bodySmall,
      );
    }
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Center(child: child),
    );
  }
}

class BookTile extends StatelessWidget {
  const BookTile({super.key, required this.book});

  final Book book;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: BookCover(url: book.coverUrl),
      title: Text(book.title, maxLines: 2, overflow: TextOverflow.ellipsis),
      subtitle: Text(
        book.authorNames,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute<void>(builder: (_) => BookDetailScreen(book: book)),
      ),
    );
  }
}
