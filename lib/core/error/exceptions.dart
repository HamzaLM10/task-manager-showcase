sealed class AppException implements Exception {
  const AppException([this.message]);

  final String? message;
}

final class NetworkException extends AppException {
  const NetworkException();
}

final class UnauthorizedException extends AppException {
  const UnauthorizedException([super.message]);
}

final class ForbiddenException extends AppException {
  const ForbiddenException([super.message]);
}

final class NotFoundException extends AppException {
  const NotFoundException([super.message]);
}

final class ValidationException extends AppException {
  const ValidationException(super.message, this.errors);
  final Map<String, List<String>> errors;
}

final class ServerException extends AppException {
  const ServerException(super.message, this.statusCode);

  final int statusCode;
}

/// السيرفر رفض الطلب مؤقتاً بسبب كثرة المحاولات (429).
/// [retryAfter] المدة التي يجب الانتظارها قبل المحاولة مجدداً.
final class RateLimitException extends AppException {
  const RateLimitException(super.message, this.retryAfter);

  final Duration retryAfter;
}

final class UnknownException extends AppException {
  const UnknownException([super.message]);
}
