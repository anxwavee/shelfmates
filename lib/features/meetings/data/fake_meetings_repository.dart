import 'package:shelfmates/core/api/api_exception.dart';
import 'package:shelfmates/features/meetings/data/meetings_repository.dart';
import 'package:shelfmates/features/meetings/model/meeting.dart';

class FakeMeetingsRepository implements MeetingsRepository {
  FakeMeetingsRepository({
    List<Meeting>? seed,
    this.delay = const Duration(milliseconds: 300),
  }) : _items = [...(seed ?? fakeMeetings)];

  final List<Meeting> _items;
  final Duration delay;

  ApiException? failWith;
  int _nextId = 100;

  Future<void> _wait() async {
    if (delay > Duration.zero) await Future<void>.delayed(delay);
    final error = failWith;
    if (error != null) throw error;
  }

  @override
  Future<List<Meeting>> fetchAll() async {
    await _wait();
    return List.unmodifiable(_items);
  }

  @override
  Future<Meeting> create(Meeting meeting) async {
    await _wait();
    final created = meeting.withId('${_nextId++}');
    _items.add(created);
    return created;
  }

  @override
  Future<Meeting> update(Meeting meeting) async {
    await _wait();
    final index = _items.indexWhere((m) => m.id == meeting.id);
    if (index == -1) throw const NotFoundException();
    _items[index] = meeting;
    return meeting;
  }

  @override
  Future<void> delete(String id) async {
    await _wait();
    final before = _items.length;
    _items.removeWhere((m) => m.id == id);
    if (_items.length == before) throw const NotFoundException();
  }
}

final List<Meeting> fakeMeetings = [
  Meeting(
    id: '1',
    bookId: 84,
    bookTitle: 'Frankenstein; Or, The Modern Prometheus',
    bookAuthor: 'Shelley, Mary Wollstonecraft',
    date: DateTime.utc(2026, 11, 20, 13),
    place: 'KBTU library, room 204',
    note: 'Who is the real monster?',
    status: MeetingStatus.done,
  ),
  Meeting(
    id: '2',
    bookId: 1342,
    bookTitle: 'Pride and Prejudice',
    bookAuthor: 'Austen, Jane',
    date: DateTime.utc(2027, 1, 15, 13),
    place: 'Coffee Boom, Tole Bi',
    note: 'Read chapters 1–20.',
  ),
  Meeting(
    id: '3',
    bookId: 2554,
    bookTitle: 'Crime and Punishment',
    bookAuthor: 'Dostoyevsky, Fyodor',
    date: DateTime.utc(2027, 2, 5, 12, 30),
    place: 'KBTU library, room 204',
  ),
];
