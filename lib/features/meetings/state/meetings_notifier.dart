import 'package:flutter/foundation.dart';
import 'package:shelfmates/core/api/api_exception.dart';
import 'package:shelfmates/core/state/load_status.dart';
import 'package:shelfmates/features/meetings/data/meetings_repository.dart';
import 'package:shelfmates/features/meetings/model/meeting.dart';

class MeetingsNotifier extends ChangeNotifier {
  MeetingsNotifier(this._repository);

  final MeetingsRepository _repository;

  List<Meeting> _items = const [];
  List<Meeting> get items => _items;

  LoadStatus status = LoadStatus.loading;
  ApiException? error;
  bool isSaving = false;
  final Set<String> deleting = {};
  bool _disposed = false;

  Future<void> load() async {
    status = LoadStatus.loading;
    error = null;
    notifyListeners();
    try {
      final meetings = await _repository.fetchAll();
      if (_disposed) return;
      _setItems(meetings);
    } on ApiException catch (e) {
      if (_disposed) return;
      error = e;
      status = LoadStatus.error;
    }
    notifyListeners();
  }

  Meeting? byId(String id) {
    for (final meeting in _items) {
      if (meeting.id == id) return meeting;
    }
    return null;
  }

  Future<ApiException?> save(Meeting meeting) async {
    if (isSaving) return null;
    isSaving = true;
    notifyListeners();
    try {
      if (meeting.isNew) {
        final created = await _repository.create(meeting);
        _setItems([..._items, created]);
      } else {
        final updated = await _repository.update(meeting);
        _setItems([
          for (final m in _items) m.id == updated.id ? updated : m,
        ]);
      }
      return null;
    } on ApiException catch (e) {
      return e;
    } finally {
      isSaving = false;
      if (!_disposed) notifyListeners();
    }
  }

  Future<ApiException?> delete(String id) async {
    if (deleting.contains(id)) return null;
    deleting.add(id);
    notifyListeners();
    try {
      await _repository.delete(id);
      _setItems(_items.where((m) => m.id != id).toList());
      return null;
    } on NotFoundException catch (e) {
      _setItems(_items.where((m) => m.id != id).toList());
      return e;
    } on ApiException catch (e) {
      return e;
    } finally {
      deleting.remove(id);
      if (!_disposed) notifyListeners();
    }
  }

  void _setItems(List<Meeting> meetings) {
    _items = [...meetings]..sort((a, b) => a.date.compareTo(b.date));
    status = _items.isEmpty ? LoadStatus.empty : LoadStatus.data;
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
