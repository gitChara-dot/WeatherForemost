sealed class DataException implements Exception {
  final String message;
  final int? errorCode;

  const DataException(this.message, this.errorCode);
  @override
  String toString() {
    return 'ERROR[$errorCode]: $message';
  }
}

final class NetworkException extends DataException {
  const NetworkException([String? message, int? errorCode])
    : super(message ?? 'No internet / connection failure', errorCode);
}

final class RequestTimeoutException extends DataException {
  const RequestTimeoutException([String? message, int? errorCode])
    : super(message ?? 'Time exceeded without response', errorCode);
}

final class UnauthorizedException extends DataException {
  const UnauthorizedException([String? message, int? errorCode = 401])
    : super(
        message ?? 'Invalid API Key or not authorized for this operation.',
        errorCode,
      );
}

final class BadRequestException extends DataException {
  const BadRequestException([String? message, int? errorCode = 400])
    : super(
        message ??
            "Server couldn't handle your request, please check valid data",
        errorCode,
      );
}

final class NotFoundException extends DataException {
  const NotFoundException([String? message, int? errorCode = 404])
    : super(message ?? 'Resource could not be found', errorCode);
}

final class RateLimitException extends DataException {
  const RateLimitException([String? message, int? errorCode = 429])
    : super(message ?? "Exceeded AccuWeather's quota", errorCode);
}

final class ServerException extends DataException {
  const ServerException([String? message, int? errorCode = 500])
    : super(message ?? "Failed operation on server's end", errorCode);
}

final class ParsingException extends DataException {
  const ParsingException([String? message, int? errorCode])
    : super(message ?? 'Unexpected response/request structure', errorCode);
}

final class UnexpectedException extends DataException {
  const UnexpectedException([String? message, int? errorCode])
    : super(message ?? 'Unknown error.', errorCode);
}
