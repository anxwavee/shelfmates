import 'package:shelfmates/core/api/json_read.dart';

enum MeetingStatus {
  planned,
  done,
  cancelled;

  String get label => switch (this) {
        MeetingStatus.planned => 'Planned',
        MeetingStatus.done => 'Done',
        MeetingStatus.cancelled => 'Cancelled',
      };
}

class Meeting {
  const Meeting({
    required this.id,
    required this.bookId,
    required this.bookTitle,
    required this.date,
    required this.place,
    this.bookAuthor,
    this.note,
    this.status = MeetingStatus.planned,
  });

  factory Meeting.fromJson(Map<String, dynamic> json) {
    final status = readNullable<String>(json, 'status');
    return Meeting(
      id: readField<String>(json, 'id'),
      bookId: readInt(json, 'bookId'),
      bookTitle: readField<String>(json, 'bookTitle'),
      bookAuthor: readNullable<String>(json, 'bookAuthor'),
      date: readDate(json, 'date'),
      place: readField<String>(json, 'place'),
      note: readNullable<String>(json, 'note'),
      status: MeetingStatus.values.asNameMap()[status] ?? MeetingStatus.planned,
    );
  }

  final String id;
  final int bookId;
  final String bookTitle;
  final String? bookAuthor;
  final DateTime date;
  final String place;
  final String? note;
  final MeetingStatus status;

  bool get isNew => id.isEmpty;

  Map<String, dynamic> toJson() => {
        'bookId': bookId,
        'bookTitle': bookTitle,
        'bookAuthor': bookAuthor,
        'date': date.toUtc().toIso8601String(),
        'place': place,
        'note': note,
        'status': status.name,
      };

  Meeting withId(String newId) => Meeting(
        id: newId,
        bookId: bookId,
        bookTitle: bookTitle,
        bookAuthor: bookAuthor,
        date: date,
        place: place,
        note: note,
        status: status,
      );
}
