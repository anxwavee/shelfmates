import 'package:shelfmates/features/meetings/model/meeting.dart';

class BookClubSummary {
  const BookClubSummary({
    required this.total,
    required this.upcoming,
    this.next,
  });

  factory BookClubSummary.forBook(
    int bookId,
    List<Meeting> meetings,
    DateTime now,
  ) {
    final forBook = meetings.where((m) => m.bookId == bookId).toList();
    final upcoming = forBook
        .where((m) => m.status == MeetingStatus.planned && m.date.isAfter(now))
        .toList()
      ..sort((a, b) => a.date.compareTo(b.date));
    return BookClubSummary(
      total: forBook.length,
      upcoming: upcoming.length,
      next: upcoming.isEmpty ? null : upcoming.first,
    );
  }

  final int total;
  final int upcoming;
  final Meeting? next;

  @override
  bool operator ==(Object other) =>
      other is BookClubSummary &&
      other.total == total &&
      other.upcoming == upcoming &&
      other.next?.id == next?.id;

  @override
  int get hashCode => Object.hash(total, upcoming, next?.id);
}
