import 'package:shelfmates/features/meetings/model/meeting.dart';

String? validatePlace(String? value) {
  final place = value?.trim() ?? '';
  if (place.isEmpty) return 'Where will the club meet?';
  if (place.length < 3) return 'At least 3 characters';
  if (place.length > 60) return 'At most 60 characters';
  return null;
}

String? validateNote(String? value) {
  if ((value ?? '').trim().length > 200) return 'At most 200 characters';
  return null;
}

String? validateMeetingDate(
  DateTime? date, {
  required MeetingStatus status,
  required DateTime now,
}) {
  if (date == null) return 'Pick a date and time';
  if (status == MeetingStatus.planned && !date.isAfter(now)) {
    return 'A planned meeting must be in the future';
  }
  return null;
}
