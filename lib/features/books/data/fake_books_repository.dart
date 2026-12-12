import 'dart:math';

import 'package:shelfmates/core/api/api_exception.dart';
import 'package:shelfmates/features/books/data/books_repository.dart';
import 'package:shelfmates/features/books/model/book.dart';
import 'package:shelfmates/features/books/model/books_page.dart';

class FakeBooksRepository implements BooksRepository {
  FakeBooksRepository({
    this.pageSize = 10,
    this.delay = const Duration(milliseconds: 300),
    List<Book>? books,
  }) : books = books ?? fakeBooks;

  final int pageSize;
  final Duration delay;
  final List<Book> books;

  ApiException? failWith;
  int calls = 0;

  @override
  Future<BooksPage> fetchPage({required int page, String query = ''}) async {
    calls++;
    if (delay > Duration.zero) await Future<void>.delayed(delay);
    final error = failWith;
    if (error != null) throw error;

    final q = query.trim().toLowerCase();
    final matching = q.isEmpty
        ? books
        : books
            .where((book) =>
                book.title.toLowerCase().contains(q) ||
                book.authorNames.toLowerCase().contains(q))
            .toList();
    final start = (page - 1) * pageSize;
    if (start >= matching.length) {
      return const BooksPage(books: [], hasMore: false);
    }
    final end = min(start + pageSize, matching.length);
    return BooksPage(
      books: matching.sublist(start, end),
      hasMore: end < matching.length,
    );
  }
}

Book _book(
  int id,
  String title,
  String author,
  int? born,
  int? died,
  int downloads,
  List<String> subjects,
) {
  return Book(
    id: id,
    title: title,
    authors: [Author(name: author, birthYear: born, deathYear: died)],
    subjects: subjects,
    languages: const ['en'],
    downloadCount: downloads,
    readUrl: 'https://www.gutenberg.org/ebooks/$id',
  );
}

final List<Book> fakeBooks = [
  _book(1342, 'Pride and Prejudice', 'Austen, Jane', 1775, 1817, 61200,
      ['Love stories', 'England -- Fiction']),
  _book(84, 'Frankenstein; Or, The Modern Prometheus',
      'Shelley, Mary Wollstonecraft', 1797, 1851, 58300, ['Science fiction']),
  _book(2701, 'Moby Dick; Or, The Whale', 'Melville, Herman', 1819, 1891, 40100,
      ['Whaling -- Fiction', 'Sea stories']),
  _book(11, "Alice's Adventures in Wonderland", 'Carroll, Lewis', 1832, 1898,
      38900, ['Fantasy fiction']),
  _book(2554, 'Crime and Punishment', 'Dostoyevsky, Fyodor', 1821, 1881, 35400,
      ['Psychological fiction', 'Russia -- Fiction']),
  _book(345, 'Dracula', 'Stoker, Bram', 1847, 1912, 33800,
      ['Horror tales', 'Vampires -- Fiction']),
  _book(1513, 'Romeo and Juliet', 'Shakespeare, William', 1564, 1616, 31900,
      ['Tragedies', 'Verona (Italy) -- Drama']),
  _book(174, 'The Picture of Dorian Gray', 'Wilde, Oscar', 1854, 1900, 30500,
      ['Portraits -- Fiction']),
  _book(98, 'A Tale of Two Cities', 'Dickens, Charles', 1812, 1870, 28700,
      ['Historical fiction', 'Paris (France) -- Fiction']),
  _book(1260, 'Jane Eyre: An Autobiography', 'Brontë, Charlotte', 1816, 1855,
      27600, ['Governesses -- Fiction', 'Love stories']),
  _book(2600, 'War and Peace', 'Tolstoy, Leo', 1828, 1910, 26100,
      ['Napoleonic Wars -- Fiction', 'Historical fiction']),
  _book(1399, 'Anna Karenina', 'Tolstoy, Leo', 1828, 1910, 25300,
      ['Married women -- Fiction', 'Russia -- Fiction']),
  _book(768, 'Wuthering Heights', 'Brontë, Emily', 1818, 1848, 24800,
      ['Love stories', 'Yorkshire (England) -- Fiction']),
  _book(1661, 'The Adventures of Sherlock Holmes', 'Doyle, Arthur Conan', 1859,
      1930, 24100, ['Detective and mystery stories']),
  _book(28054, 'The Brothers Karamazov', 'Dostoyevsky, Fyodor', 1821, 1881,
      23500, ['Fathers and sons -- Fiction']),
  _book(1400, 'Great Expectations', 'Dickens, Charles', 1812, 1870, 22900,
      ['Orphans -- Fiction', 'Bildungsromans']),
  _book(1184, 'The Count of Monte Cristo', 'Dumas, Alexandre', 1802, 1870,
      22200, ['Adventure stories', 'Revenge -- Fiction']),
  _book(514, 'Little Women', 'Alcott, Louisa May', 1832, 1888, 21600,
      ['Sisters -- Fiction', 'Domestic fiction']),
  _book(120, 'Treasure Island', 'Stevenson, Robert Louis', 1850, 1894, 20800,
      ['Pirates -- Fiction', 'Adventure stories']),
  _book(43, 'The Strange Case of Dr. Jekyll and Mr. Hyde',
      'Stevenson, Robert Louis', 1850, 1894, 20100, ['Horror tales']),
  _book(5200, 'Metamorphosis', 'Kafka, Franz', 1883, 1924, 19700,
      ['Psychological fiction']),
  _book(
      1727, 'The Odyssey', 'Homer', null, null, 19000, ['Epic poetry, Greek']),
  _book(996, 'Don Quixote', 'Cervantes Saavedra, Miguel de', 1547, 1616, 18400,
      ['Knights and knighthood -- Fiction']),
  _book(158, 'Emma', 'Austen, Jane', 1775, 1817, 17800,
      ['Young women -- Fiction', 'Love stories']),
  _book(161, 'Sense and Sensibility', 'Austen, Jane', 1775, 1817, 17200,
      ['Sisters -- Fiction']),
  _book(105, 'Persuasion', 'Austen, Jane', 1775, 1817, 16500, ['Love stories']),
  _book(145, 'Middlemarch', 'Eliot, George', 1819, 1880, 15900,
      ['Domestic fiction']),
  _book(35, 'The Time Machine', 'Wells, H. G. (Herbert George)', 1866, 1946,
      15300, ['Time travel -- Fiction', 'Science fiction']),
  _book(36, 'The War of the Worlds', 'Wells, H. G. (Herbert George)', 1866,
      1946, 14700, ['Martians -- Fiction', 'Science fiction']),
  _book(219, 'Heart of Darkness', 'Conrad, Joseph', 1857, 1924, 14100,
      ['Congo River -- Fiction']),
  _book(1232, 'The Prince', 'Machiavelli, Niccolò', 1469, 1527, 13500,
      ['Political science']),
  _book(2680, 'Meditations', 'Marcus Aurelius', 121, 180, 12900,
      ['Stoics', 'Ethics']),
  _book(135, 'Les Misérables', 'Hugo, Victor', 1802, 1885, 12300,
      ['Historical fiction', 'Paris (France) -- Fiction']),
  _book(2638, 'The Idiot', 'Dostoyevsky, Fyodor', 1821, 1881, 11700,
      ['Russia -- Fiction']),
  _book(1081, 'Dead Souls', 'Gogol, Nikolai Vasilevich', 1809, 1852, 11100,
      ['Satire', 'Russia -- Fiction']),
  _book(47935, 'Fathers and Children', 'Turgenev, Ivan Sergeevich', 1818, 1883,
      10500, ['Fathers and sons -- Fiction', 'Nihilism']),
];
