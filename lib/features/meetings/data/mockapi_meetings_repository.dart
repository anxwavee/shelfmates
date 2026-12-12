import 'package:shelfmates/core/api/api_client.dart';
import 'package:shelfmates/core/api/json_read.dart';
import 'package:shelfmates/features/meetings/data/meetings_repository.dart';
import 'package:shelfmates/features/meetings/model/meeting.dart';

class MockApiMeetingsRepository implements MeetingsRepository {
  MockApiMeetingsRepository(this._api);

  final ApiClient _api;

  @override
  Future<List<Meeting>> fetchAll() async {
    final json = await _api.get('/meetings');
    return readObjectList({'meetings': json}, 'meetings')
        .map(Meeting.fromJson)
        .toList();
  }

  @override
  Future<Meeting> create(Meeting meeting) async {
    final json = await _api.post('/meetings', meeting.toJson());
    return Meeting.fromJson(asJsonMap(json, 'meeting'));
  }

  @override
  Future<Meeting> update(Meeting meeting) async {
    final json = await _api.put('/meetings/${meeting.id}', meeting.toJson());
    return Meeting.fromJson(asJsonMap(json, 'meeting'));
  }

  @override
  Future<void> delete(String id) => _api.delete('/meetings/$id');
}
