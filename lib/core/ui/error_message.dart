import 'package:shelfmates/core/api/api_exception.dart';

String errorMessage(ApiException error) => switch (error) {
      NoConnectionException() =>
        "You're offline. Check the connection and try again.",
      UnauthorizedException() =>
        'Your session has expired. Please sign in again.',
      NotFoundException() => 'This item is gone. Go back and refresh.',
      ServerException(:final statusCode) =>
        'The server had a problem (status $statusCode). Try again.',
      BadResponseException() => 'Something went wrong reading the data.',
    };
