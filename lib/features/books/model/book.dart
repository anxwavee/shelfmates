import 'package:shelfmates/core/api/json_read.dart';

class Author {
  const Author({required this.name, this.birthYear, this.deathYear});

  factory Author.fromJson(Map<String, dynamic> json) => Author(
        name: readField<String>(json, 'name'),
        birthYear: readNullable<int>(json, 'birth_year'),
        deathYear: readNullable<int>(json, 'death_year'),
      );

  final String name;
  final int? birthYear;
  final int? deathYear;

  String get lifespan {
    final born = birthYear;
    if (born == null) return '';
    return '$born–${deathYear ?? ''}';
  }
}

class Book {
  const Book({
    required this.id,
    required this.title,
    required this.authors,
    this.subjects = const [],
    this.languages = const [],
    this.downloadCount = 0,
    this.coverUrl,
    this.readUrl,
  });

  factory Book.fromJson(Map<String, dynamic> json) {
    final formats = readNullable<Map<String, dynamic>>(json, 'formats') ??
        const <String, dynamic>{};
    return Book(
      id: readField<int>(json, 'id'),
      title: readField<String>(json, 'title'),
      authors: readObjectList(json, 'authors').map(Author.fromJson).toList(),
      subjects: readStringList(json, 'subjects'),
      languages: readStringList(json, 'languages'),
      downloadCount: readNullable<int>(json, 'download_count') ?? 0,
      coverUrl: _stringFormat(formats, (type) => type == 'image/jpeg'),
      readUrl: _stringFormat(formats, (type) => type.startsWith('text/html')),
    );
  }

  final int id;
  final String title;
  final List<Author> authors;
  final List<String> subjects;
  final List<String> languages;
  final int downloadCount;
  final String? coverUrl;
  final String? readUrl;

  String get authorNames => authors.isEmpty
      ? 'Unknown author'
      : authors.map((author) => author.name).join(', ');

  static String? _stringFormat(
    Map<String, dynamic> formats,
    bool Function(String type) matches,
  ) {
    for (final entry in formats.entries) {
      final value = entry.value;
      if (matches(entry.key) && value is String) return value;
    }
    return null;
  }
}
