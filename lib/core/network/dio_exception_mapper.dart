import 'package:dio/dio.dart';
import 'package:weather_foremost/core/error/exceptions.dart';

DataException mapper(DioException e) {
  if (e.error case final DataException dataException) return dataException;

  final rawMessage = e.message;
  final String? message = (rawMessage != null && rawMessage.trim().isNotEmpty)
      ? rawMessage
      : null;

  final int? code = e.response?.statusCode;

  return switch (e.type) {
    DioExceptionType.connectionTimeout ||
    DioExceptionType.sendTimeout ||
    DioExceptionType.receiveTimeout ||
    DioExceptionType.transformTimeout => RequestTimeoutException(message),
    DioExceptionType.badCertificate ||
    DioExceptionType.cancel ||
    DioExceptionType.connectionError => NetworkException(message),
    DioExceptionType.badResponse => _statusCodeHelper(message, code),
    DioExceptionType.unknown => UnexpectedException(message),
  };
}

DataException _statusCodeHelper(String? message, int? code) {
  if (code == null) return UnexpectedException(message);

  return switch (code) {
    400 => BadRequestException(message, code),
    401 || 403 => UnauthorizedException(message, code),
    404 => NotFoundException(message, code),
    429 => RateLimitException(message, code),
    >= 500 => ServerException(message, code),
    _ => UnexpectedException(message, code),
  };
}
