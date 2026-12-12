import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shelfmates/core/api/api_client.dart';
import 'package:shelfmates/core/api/api_exception.dart';
import 'package:shelfmates/core/ui/error_message.dart';

ApiClient clientReturning(int status, String body, {void Function()? on401}) {
  return ApiClient(
    baseUrl: 'https://example.test',
    client: MockClient((request) async => http.Response(body, status)),
    onUnauthorized: on401,
  );
}

void main() {
  group('ApiClient maps every failure to an ApiException', () {
    test('200 returns the decoded JSON', () async {
      final api = clientReturning(200, '{"ok": true}');
      expect(await api.get('/x'), {'ok': true});
    });

    test('401 throws UnauthorizedException and calls onUnauthorized', () async {
      var called = false;
      final api = clientReturning(401, '', on401: () => called = true);
      await expectLater(api.get('/x'), throwsA(isA<UnauthorizedException>()));
      expect(called, isTrue);
    });

    test('404 throws NotFoundException', () async {
      final api = clientReturning(404, 'Not found');
      await expectLater(api.get('/x'), throwsA(isA<NotFoundException>()));
    });

    test('503 throws ServerException with the status', () async {
      final api = clientReturning(503, 'down');
      await expectLater(
        api.get('/x'),
        throwsA(
            isA<ServerException>().having((e) => e.statusCode, 'status', 503)),
      );
    });

    test('a socket error throws NoConnectionException', () async {
      final api = ApiClient(
        baseUrl: 'https://example.test',
        client: MockClient((_) async => throw const SocketException('down')),
      );
      await expectLater(api.get('/x'), throwsA(isA<NoConnectionException>()));
    });

    test('a body that is not JSON throws BadResponseException', () async {
      final api = clientReturning(200, '<html>');
      await expectLater(api.get('/x'), throwsA(isA<BadResponseException>()));
    });

    test('sends the bearer token and the query', () async {
      late http.BaseRequest seen;
      final api = ApiClient(
        baseUrl: 'https://example.test',
        tokenProvider: () async => 'abc',
        client: MockClient((request) async {
          seen = request;
          return http.Response('[]', 200);
        }),
      );
      await api.get('/books/', query: {'page': '2'});
      expect(seen.headers['Authorization'], 'Bearer abc');
      expect(seen.url.toString(), 'https://example.test/books/?page=2');
    });
  });

  test('every ApiException has its own message', () {
    const errors = <ApiException>[
      NoConnectionException(),
      UnauthorizedException(),
      NotFoundException(),
      ServerException(503),
      BadResponseException('title'),
    ];
    final messages = errors.map(errorMessage).toSet();
    expect(messages, hasLength(errors.length));
    expect(errorMessage(const ServerException(503)), contains('503'));
  });
}
