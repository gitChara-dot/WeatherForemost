import 'package:equatable/equatable.dart';

sealed class Failure extends Equatable {
  final String message;
  const Failure(this.message);

  @override
  List<Object?> get props => [message];
}

final class NetworkFailure extends Failure {
  const NetworkFailure([
    super.message = "Internet connection failed. Please check your settings.",
  ]);
}

final class RequestTimeoutFailure extends Failure {
  const RequestTimeoutFailure([
    super.message = "Server took too long to answer. Please try later.",
  ]);
}

final class UnauthorizedFailure extends Failure {
  const UnauthorizedFailure._(super.message);

  factory UnauthorizedFailure([bool hasApiKey = false]) {
    String message = "Missing API Key. Please configure it safely.";
    if (hasApiKey) {
      message = "Not authorized to do this operation on your current profile.";
    }
    return UnauthorizedFailure._(message);
  }
}

final class BadRequestFailure extends Failure {
  const BadRequestFailure([
    super.message = "Server couldn't answer properly. Please check input data.",
  ]);
}

final class NotFoundFailure extends Failure {
  const NotFoundFailure([
    super.message = "Resource not found on server's side. Try again with different options.",
  ]);
}

final class RateLimitFailure extends Failure {
  const RateLimitFailure([
    super.message = "AccuWeather API Quota exceeded. Try later, upgrade, or change the key.",
  ]);
}

final class ServerFailure extends Failure {
  const ServerFailure([
    super.message = "Server couldn't process your request. Try again later.",
  ]);
}

final class ParsingFailure extends Failure {
  const ParsingFailure([
    super.message = "Unable to parse server's data. Try again later.",
  ]);
}

final class UnexpectedFailure extends Failure {
  const UnexpectedFailure([
    super.message = "An un expected error has occurred. Please try again.",
  ]);
}
