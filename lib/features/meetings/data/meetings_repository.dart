import 'package:shelfmates/features/meetings/model/meeting.dart';

abstract interface class MeetingsRepository {
  Future<List<Meeting>> fetchAll();
  Future<Meeting> create(Meeting meeting);
  Future<Meeting> update(Meeting meeting);
  Future<void> delete(String id);
}
