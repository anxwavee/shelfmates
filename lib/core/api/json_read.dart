import 'dart:developer';

import 'package:shelfmates/core/api/api_exception.dart';

Never _bad(String field, Object? value) {
  log('Unexpected value for "$field": $value', name: 'json');
  throw BadResponseException(field);
}

Map<String, dynamic> asJsonMap(Object? value, String field) {
  if (value is Map<String, dynamic>) return value;
  _bad(field, value);
}

T readField<T>(Map<String, dynamic> json, String field) {
  final value = json[field];
  if (value is T) return value;
  _bad(field, value);
}

T? readNullable<T>(Map<String, dynamic> json, String field) {
  final value = json[field];
  if (value == null) return null;
  if (value is T) return value;
  _bad(field, value);
}

int readInt(Map<String, dynamic> json, String field) {
  final value = json[field];
  if (value is int) return value;
  if (value is String) {
    final parsed = int.tryParse(value);
    if (parsed != null) return parsed;
  }
  _bad(field, value);
}

DateTime readDate(Map<String, dynamic> json, String field) {
  final value = json[field];
  if (value is String) {
    final parsed = DateTime.tryParse(value);
    if (parsed != null) return parsed;
  }
  _bad(field, value);
}

List<Map<String, dynamic>> readObjectList(
  Map<String, dynamic> json,
  String field,
) {
  final value = json[field];
  if (value is! List) _bad(field, value);
  return [for (final item in value) asJsonMap(item, field)];
}

List<String> readStringList(Map<String, dynamic> json, String field) {
  final value = json[field];
  if (value is! List) return const [];
  return value.whereType<String>().toList();
}
