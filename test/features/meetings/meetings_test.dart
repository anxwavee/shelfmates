import 'package:flutter_test/flutter_test.dart';
import 'package:shelfmates/core/api/api_exception.dart';
import 'package:shelfmates/core/state/load_status.dart';
import 'package:shelfmates/features/meetings/data/fake_meetings_repository.dart';
import 'package:shelfmates/features/meetings/model/book_club_summary.dart';
import 'package:shelfmates/features/meetings/model/meeting.dart';
import 'package:shelfmates/features/meetings/model/meeting_validators.dart';
import 'package:shelfmates/features/meetings/state/meetings_notifier.dart';

final now = DateTime.utc(2026, 12, 13, 12);

Meeting meeting(String id, int bookId, DateTime date,
        [MeetingStatus status = MeetingStatus.planned]) =>
    Meeting(
      id: id,
      bookId: bookId,
      bookTitle: 'Book $bookId',
      date: date,
      place: 'Library',
      status: status,
    );

void main() {
  group('Meeting JSON', () {
    test('fromJson accepts MockAPI data (string ids, nullable note)', () {
      final m = Meeting.fromJson({
        'id': '7',
        'bookId': '1342',
        'bookTitle': 'Pride and Prejudice',
        'date': '2027-01-15T13:00:00.000Z',
        'place': 'Library',
        'note': null,
        'status': 'done',
      });
      expect(m.bookId, 1342);
      expect(m.note, isNull);
      expect(m.bookAuthor, isNull);
      expect(m.status, MeetingStatus.done);
      expect(m.date.isAtSameMomentAs(DateTime.utc(2027, 1, 15, 13)), isTrue);
    });

    test('toJson → fromJson keeps every field', () {
      final original = meeting('1', 84, DateTime.utc(2027, 3, 1, 10));
      final copy = Meeting.fromJson({...original.toJson(), 'id': '1'});
      expect(copy.bookId, 84);
      expect(copy.place, 'Library');
      expect(copy.status, MeetingStatus.planned);
      expect(copy.date.isAtSameMomentAs(original.date), isTrue);
      expect(original.toJson().containsKey('id'), isFalse);
    });

    test('a bad date is a BadResponseException naming the field', () {
      expect(
        () => Meeting.fromJson({
          'id': '1',
          'bookId': 1,
          'bookTitle': 'x',
          'date': 'tomorrow',
          'place': 'Library',
        }),
        throwsA(
            isA<BadResponseException>().having((e) => e.field, 'f', 'date')),
      );
    });
  });

  test('BookClubSummary joins a book with its meetings', () {
    final meetings = [
      meeting('1', 84, DateTime.utc(2026, 11, 1), MeetingStatus.done),
      meeting('2', 84, DateTime.utc(2027, 2, 1)),
      meeting('3', 84, DateTime.utc(2027, 1, 1)),
      meeting('4', 1342, DateTime.utc(2027, 1, 5)),
      meeting('5', 84, DateTime.utc(2027, 1, 2), MeetingStatus.cancelled),
    ];
    final summary = BookClubSummary.forBook(84, meetings, now);
    expect(summary.total, 4);
    expect(summary.upcoming, 2);
    expect(summary.next?.id, '3');

    final none = BookClubSummary.forBook(999, meetings, now);
    expect(none.total, 0);
    expect(none.next, isNull);
  });

  group('validators', () {
    test('place is required, 3 to 60 characters', () {
      expect(validatePlace(''), isNotNull);
      expect(validatePlace('ab'), isNotNull);
      expect(validatePlace('a' * 61), isNotNull);
      expect(validatePlace('Library'), isNull);
    });

    test('a planned meeting must be in the future, a done one need not', () {
      final past = now.subtract(const Duration(days: 1));
      final future = now.add(const Duration(days: 1));
      expect(
        validateMeetingDate(null, status: MeetingStatus.planned, now: now),
        isNotNull,
      );
      expect(
        validateMeetingDate(past, status: MeetingStatus.planned, now: now),
        isNotNull,
      );
      expect(
        validateMeetingDate(past, status: MeetingStatus.done, now: now),
        isNull,
      );
      expect(
        validateMeetingDate(future, status: MeetingStatus.planned, now: now),
        isNull,
      );
    });
  });

  group('MeetingsNotifier', () {
    late FakeMeetingsRepository repo;
    late MeetingsNotifier meetings;

    setUp(() {
      repo = FakeMeetingsRepository(delay: Duration.zero);
      meetings = MeetingsNotifier(repo);
    });

    test('loads the seed sorted by date', () async {
      await meetings.load();
      expect(meetings.status, LoadStatus.data);
      final dates = meetings.items.map((m) => m.date).toList();
      final sorted = [...dates]..sort();
      expect(dates, sorted);
    });

    test('create, update and delete change the list', () async {
      await meetings.load();
      final count = meetings.items.length;

      final error = await meetings.save(meeting('', 11, DateTime.utc(2027, 5)));
      expect(error, isNull);
      expect(meetings.items, hasLength(count + 1));
      final created = meetings.items.firstWhere((m) => m.bookId == 11);
      expect(created.id, isNotEmpty);

      await meetings.save(Meeting(
        id: created.id,
        bookId: 11,
        bookTitle: 'Book 11',
        date: created.date,
        place: 'Canteen',
      ));
      expect(meetings.byId(created.id)?.place, 'Canteen');

      expect(await meetings.delete(created.id), isNull);
      expect(meetings.byId(created.id), isNull);
      expect(meetings.items, hasLength(count));
    });

    test('offline load is the error state with the exception kept', () async {
      repo.failWith = const NoConnectionException();
      await meetings.load();
      expect(meetings.status, LoadStatus.error);
      expect(meetings.error, isA<NoConnectionException>());
    });

    test('deleting a meeting that is gone returns 404 and drops it', () async {
      await meetings.load();
      final id = meetings.items.first.id;
      await repo.delete(id);
      final error = await meetings.delete(id);
      expect(error, isA<NotFoundException>());
      expect(meetings.byId(id), isNull);
    });
  });
}
