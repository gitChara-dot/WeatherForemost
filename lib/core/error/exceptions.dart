abstract class DataException implements Exception {
  final String message;
  final int? errorCode;

  const DataException(this.message, this.errorCode);
  @override
  String toString() {
    return 'ERROR[$errorCode]: $message';
  }
}

class NetworkException extends DataException {
  const NetworkException([
    super.message = "No internet / connection failure",
    super.errorCode,
  ]);
}

class RequestTimeoutException extends DataException {
  const RequestTimeoutException([
    super.message = "Time exceeded without response",
    super.errorCode,
  ]);
}

class UnauthorizedException extends DataException {
  const UnauthorizedException._(super.message, super.errorCode);

  factory UnauthorizedException([bool hasApiKey = false]) {
    String message = "Missing API Key";
    int code = 401;
    if (hasApiKey) {
      code = 403;
      message = "Not authorized.";
    }
    return UnauthorizedException._(message, code);
  }
}

class BadRequestException extends DataException {
  const BadRequestException([
    super.message =
        "Server couldn't handle your request, please check valid data",
    super.errorCode = 400,
  ]);
}

class NotFoundException extends DataException {
  const NotFoundException([
    super.message = "Resource could not be found",
    super.errorCode = 404,
  ]);
}

class RateLimitException extends DataException {
  const RateLimitException([
    super.message = "Exceeded AccuWeather's quota",
    super.errorCode = 429,
  ]);
}

class ServerException extends DataException {
  const ServerException([
    super.message = "Failed operation on server's end",
    super.errorCode = 500,
  ]);
}

class ParsingException extends DataException {
  const ParsingException([
    super.message = "Unexpected response/request structure",
    super.errorCode,
  ]);
}
