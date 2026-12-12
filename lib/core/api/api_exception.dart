sealed class ApiException implements Exception {
  const ApiException(this.message);

  final String message;

  @override
  String toString() => '$runtimeType: $message';
}

final class NoConnectionException extends ApiException {
  const NoConnectionException([super.message = 'No connection']);
}

final class UnauthorizedException extends ApiException {
  const UnauthorizedException([super.message = 'Unauthorized']);
}

final class NotFoundException extends ApiException {
  const NotFoundException([super.message = 'Not found']);
}

final class ServerException extends ApiException {
  const ServerException(this.statusCode, [super.message = 'Server error']);

  final int statusCode;
}

final class BadResponseException extends ApiException {
  const BadResponseException(this.field, [super.message = 'Bad response']);

  final String field;
}
