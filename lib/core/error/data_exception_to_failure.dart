import 'package:weather_foremost/core/error/exceptions.dart';
import 'package:weather_foremost/core/error/failures.dart';

/// Maps a data-layer [DataException] to a user-safe domain [Failure].
///
/// Because [DataException] is `sealed`, Dart enforces exhaustiveness at compile
/// time whenever a new exception subtype is added.
Failure mapDataExceptionToFailure(DataException exception) {
  return switch (exception) {
    NetworkException() => const NetworkFailure(),
    RequestTimeoutException() => const RequestTimeoutFailure(),
    UnauthorizedException() => const UnauthorizedFailure(),
    BadRequestException() => const BadRequestFailure(),
    NotFoundException() => const NotFoundFailure(),
    RateLimitException() => const RateLimitFailure(),
    ServerException() => const ServerFailure(),
    ParsingException() => const ParsingFailure(),
    UnexpectedException() => const UnexpectedFailure(),
  };
}
