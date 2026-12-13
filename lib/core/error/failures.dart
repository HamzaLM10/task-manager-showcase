import 'package:equatable/equatable.dart';

import 'exceptions.dart';

sealed class Failure extends Equatable {
  const Failure([this.serverMessage]);

  final String? serverMessage;

  @override
  List<Object?> get props => [serverMessage];
}

final class NetworkFailure extends Failure {
  const NetworkFailure();
}

final class UnauthorizedFailure extends Failure {
  const UnauthorizedFailure([super.serverMessage]);
}

final class ForbiddenFailure extends Failure {
  const ForbiddenFailure([super.serverMessage]);
}

final class NotFoundFailure extends Failure {
  const NotFoundFailure([super.serverMessage]);
}

final class ValidationFailure extends Failure {
  const ValidationFailure(super.serverMessage, this.fieldErrors);

  final Map<String, List<String>> fieldErrors;

  @override
  List<Object?> get props => [serverMessage, fieldErrors];
}

final class ServerFailure extends Failure {
  const ServerFailure([super.serverMessage]);
}

/// طلب مرفوض مؤقتاً (429 من السيرفر أو قفل محاولات الدخول محلياً).
/// [retryAt] اللحظة التي يُسمح فيها بالمحاولة مجدداً.
final class RateLimitedFailure extends Failure {
  const RateLimitedFailure(this.retryAt, [super.serverMessage]);

  final DateTime retryAt;

  Duration remainingAt(DateTime now) {
    final remaining = retryAt.difference(now);
    return remaining.isNegative ? Duration.zero : remaining;
  }

  @override
  List<Object?> get props => [serverMessage, retryAt];
}

final class UnknownFailure extends Failure {
  const UnknownFailure([super.serverMessage]);
}

extension AppExceptionToFailure on AppException {
  Failure toFailure() {
    return switch (this) {
      NetworkException() => const NetworkFailure(),
      UnauthorizedException(:final message) => UnauthorizedFailure(message),
      ForbiddenException(:final message) => ForbiddenFailure(message),
      NotFoundException(:final message) => NotFoundFailure(message),
      ValidationException(:final message, :final errors) => ValidationFailure(
        message,
        errors,
      ),
      ServerException(:final message) => ServerFailure(message),
      RateLimitException(:final message, :final retryAfter) =>
        RateLimitedFailure(DateTime.now().add(retryAfter), message),
      UnknownException(:final message) => UnknownFailure(message),
    };
  }
}
