import 'dart:io' show SocketException;

import 'package:dio/dio.dart';

import '../error/exceptions.dart';
import 'api_response.dart';

class ApiClient {
  ApiClient(this._dio);

  final Dio _dio;

  Future<ApiResponse> get(
    String path, {
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) {
    return _send(
      () => _dio.get<dynamic>(
        path,
        queryParameters: queryParameters,
        options: options,
      ),
    );
  }

  Future<ApiResponse> post(
    String path, {
    Object? data,
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) {
    return _send(
      () => _dio.post<dynamic>(
        path,
        data: data,
        queryParameters: queryParameters,
        options: options,
      ),
    );
  }

  Future<ApiResponse> put(
    String path, {
    Object? data,
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) {
    return _send(
      () => _dio.put<dynamic>(
        path,
        data: data,
        queryParameters: queryParameters,
        options: options,
      ),
    );
  }

  Future<ApiResponse> patch(
    String path, {
    Object? data,
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) {
    return _send(
      () => _dio.patch<dynamic>(
        path,
        data: data,
        queryParameters: queryParameters,
        options: options,
      ),
    );
  }

  Future<ApiResponse> delete(
    String path, {
    Object? data,
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) {
    return _send(
      () => _dio.delete<dynamic>(
        path,
        data: data,
        queryParameters: queryParameters,
        options: options,
      ),
    );
  }

  Future<ApiResponse> _send(
    Future<Response<dynamic>> Function() request,
  ) async {
    try {
      return _parse(await request());
    } on DioException catch (e) {
      final inner = e.error;
      if (inner is AppException) {
        throw inner;
      }
      throw _mapDioException(e);
    }
  }

  ApiResponse _parse(Response<dynamic> response) {
    final body = response.data;
    if (body is Map<String, dynamic>) {
      return ApiResponse.fromJson(body);
    }
    return ApiResponse(statusCode: response.statusCode ?? 0);
  }

  AppException _mapDioException(DioException e) {
    if (e.error is SocketException) {
      return const NetworkException();
    }
    return switch (e.type) {
      DioExceptionType.connectionTimeout ||
      DioExceptionType.sendTimeout ||
      DioExceptionType.receiveTimeout ||
      DioExceptionType.connectionError => const NetworkException(),
      DioExceptionType.badResponse => _mapBadResponse(e.response),
      _ => UnknownException(e.message),
    };
  }

  AppException _mapBadResponse(Response<dynamic>? response) {
    final status = response?.statusCode ?? 0;
    final body = response?.data;

    String? message;
    var fieldErrors = <String, List<String>>{};
    if (body is Map<String, dynamic>) {
      message = body['message'] as String?;
      fieldErrors = _parseFieldErrors(body['errors']);
    }

    return switch (status) {
      401 => UnauthorizedException(message),
      403 => ForbiddenException(message),
      404 => NotFoundException(message),
      422 => ValidationException(message, fieldErrors),
      429 => RateLimitException(message, _retryAfter(response)),
      >= 500 => ServerException(message, status),
      _ => UnknownException(message),
    };
  }

  /// السيرفر يرسل المدة في retry_after_seconds (وأحياناً في هيدر Retry-After).
  /// إن غابا نفترض دقيقة، وهي أقل مدة قفل في سياستنا.
  Duration _retryAfter(Response<dynamic>? response) {
    final body = response?.data;
    if (body is Map<String, dynamic>) {
      final seconds = body['retry_after_seconds'];
      if (seconds is num) {
        return Duration(seconds: seconds.ceil());
      }
    }
    final header = response?.headers.value('retry-after');
    final parsed = int.tryParse(header ?? '');
    return Duration(seconds: parsed == null || parsed <= 0 ? 60 : parsed);
  }

  Map<String, List<String>> _parseFieldErrors(Object? raw) {
    if (raw is! Map<String, dynamic>) {
      return const {};
    }
    return raw.map(
      (key, value) => MapEntry(
        key,
        value is List
            ? value.map((item) => item.toString()).toList()
            : [value.toString()],
      ),
    );
  }
}
