import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shelfmates/core/format.dart';
import 'package:shelfmates/features/books/model/book.dart';
import 'package:shelfmates/features/books/ui/book_cover.dart';
import 'package:shelfmates/features/meetings/model/book_club_summary.dart';
import 'package:shelfmates/features/meetings/state/meetings_notifier.dart';
import 'package:shelfmates/features/meetings/ui/meeting_form_screen.dart';
import 'package:url_launcher/url_launcher.dart';

class BookDetailScreen extends StatelessWidget {
  const BookDetailScreen({super.key, required this.book});

  final Book book;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(book.title, maxLines: 1, overflow: TextOverflow.ellipsis),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute<void>(
            builder: (_) => MeetingFormScreen.create(book: book),
          ),
        ),
        icon: const Icon(Icons.event),
        label: const Text('Schedule meeting'),
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final info = _BookInfo(book: book);
          if (constraints.maxWidth >= 600) {
            return Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.all(24),
                  child: BookCover(url: book.coverUrl, width: 180),
                ),
                Expanded(child: SingleChildScrollView(child: info)),
              ],
            );
          }
          return ListView(
            padding: const EdgeInsets.only(top: 16),
            children: [
              Center(child: BookCover(url: book.coverUrl, width: 140)),
              info,
            ],
          );
        },
      ),
    );
  }
}

class _BookInfo extends StatelessWidget {
  const _BookInfo({required this.book});

  final Book book;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final lifespans = book.authors
        .where((a) => a.lifespan.isNotEmpty)
        .map((a) => '${a.name} (${a.lifespan})');
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(book.title, style: text.headlineSmall),
          const SizedBox(height: 4),
          Text(book.authorNames, style: text.titleMedium),
          if (lifespans.isNotEmpty) Text(lifespans.join(', ')),
          const SizedBox(height: 12),
          Text(
            '${book.downloadCount} downloads · '
            '${book.languages.join(', ').toUpperCase()}',
            style: text.bodySmall,
          ),
          const SizedBox(height: 16),
          _ClubSummaryCard(bookId: book.id),
          const SizedBox(height: 16),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [for (final s in book.subjects) Chip(label: Text(s))],
          ),
          if (book.readUrl != null) ...[
            const SizedBox(height: 16),
            OutlinedButton.icon(
              onPressed: () => _openReader(context, book),
              icon: const Icon(Icons.open_in_browser),
              label: const Text('Read it free on Project Gutenberg'),
            ),
          ],
        ],
      ),
    );
  }
}

Future<void> _openReader(BuildContext context, Book book) async {
  final url = book.readUrl;
  if (url == null) return;
  final messenger = ScaffoldMessenger.of(context);
  final opened = await launchUrl(
    Uri.parse(url),
    mode: LaunchMode.externalApplication,
  );
  if (!opened) {
    messenger.showSnackBar(
      const SnackBar(content: Text('Could not open the browser.')),
    );
  }
}

class _ClubSummaryCard extends StatelessWidget {
  const _ClubSummaryCard({required this.bookId});

  final int bookId;

  @override
  Widget build(BuildContext context) {
    final summary = context.select<MeetingsNotifier, BookClubSummary>(
      (m) => BookClubSummary.forBook(bookId, m.items, DateTime.now()),
    );
    final next = summary.next;
    return Card(
      child: ListTile(
        leading: const Icon(Icons.groups),
        title: Text(
          summary.total == 0
              ? 'The club has not read this one yet'
              : 'Club meetings for this book: ${summary.total}',
        ),
        subtitle: Text(
          next == null
              ? 'No upcoming meeting'
              : 'Next: ${formatDateTime(next.date)} · ${next.place}',
        ),
      ),
    );
  }
}
