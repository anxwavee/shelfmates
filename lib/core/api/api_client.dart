import 'dart:async';
import 'dart:convert';
import 'dart:developer';
import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:shelfmates/core/api/api_exception.dart';

class ApiClient {
  ApiClient({
    required this.baseUrl,
    http.Client? client,
    this.tokenProvider,
    this.onUnauthorized,
    this.timeout = const Duration(seconds: 20),
  }) : _client = client ?? http.Client();

  final String baseUrl;
  final http.Client _client;

  final Future<String?> Function()? tokenProvider;

  final void Function()? onUnauthorized;

  final Duration timeout;

  Uri uri(String path, [Map<String, String>? query]) {
    final base = Uri.parse('$baseUrl$path');
    if (query == null || query.isEmpty) return base;
    return base.replace(queryParameters: query);
  }

  Future<dynamic> get(String path, {Map<String, String>? query}) =>
      send('GET', uri(path, query));

  Future<dynamic> post(String path, Map<String, dynamic> body) =>
      send('POST', uri(path), body: body);

  Future<dynamic> put(String path, Map<String, dynamic> body) =>
      send('PUT', uri(path), body: body);

  Future<void> delete(String path) => send('DELETE', uri(path));

  Future<dynamic> send(
    String method,
    Uri target, {
    Map<String, dynamic>? body,
  }) async {
    final request = http.Request(method, target);
    request.headers['Accept'] = 'application/json';
    final token = await tokenProvider?.call();
    if (token != null) request.headers['Authorization'] = 'Bearer $token';
    if (body != null) {
      request.headers['Content-Type'] = 'application/json';
      request.body = jsonEncode(body);
    }

    final http.Response response;
    try {
      final streamed = await _client.send(request).timeout(timeout);
      response = await http.Response.fromStream(streamed);
    } on SocketException {
      throw const NoConnectionException();
    } on TimeoutException {
      throw const NoConnectionException('Request timed out');
    } on http.ClientException {
      throw const NoConnectionException();
    }
    return _decode(response);
  }

  dynamic _decode(http.Response response) {
    final code = response.statusCode;
    if (code == 401) {
      onUnauthorized?.call();
      throw const UnauthorizedException();
    }
    if (code == 404) throw const NotFoundException();
    if (code < 200 || code >= 300) throw ServerException(code);
    if (response.body.isEmpty) return null;
    try {
      return jsonDecode(response.body);
    } on FormatException catch (e) {
      log('Body is not JSON', name: 'ApiClient', error: e);
      throw const BadResponseException('body');
    }
  }
}
