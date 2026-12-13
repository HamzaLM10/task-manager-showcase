import 'dart:developer' as developer;

import 'exceptions.dart';
import 'failures.dart';

sealed class Result<T> {
  const Result();

  R fold<R>(
    R Function(Failure failure) onFailure,
    R Function(T data) onSuccess,
  ) {
    return switch (this) {
      Success<T>(:final data) => onSuccess(data),
      Err<T>(:final failure) => onFailure(failure),
    };
  }
}

final class Success<T> extends Result<T> {
  const Success(this.data);

  final T data;
}

final class Err<T> extends Result<T> {
  const Err(this.failure);

  final Failure failure;
}

Future<Result<T>> guardResult<T>(Future<T> Function() action) async {
  try {
    return Success<T>(await action());
  } on AppException catch (e) {
    return Err<T>(e.toFailure());
  } catch (e, stackTrace) {
    developer.log('Unexpected error', error: e, stackTrace: stackTrace);
    return Err<T>(const UnknownFailure());
  }
}