// ignore_for_file: prefer_initializing_formals
import 'package:dio/dio.dart';

import '../auth/auth_tokens.dart';
import '../auth/session_expired_notifier.dart';
import '../auth/token_storage.dart';

const String skipAuthKey = 'skipAuth';

Options skipAuthOptions() => Options(extra: {skipAuthKey: true});

class AuthInterceptor extends QueuedInterceptor {
  AuthInterceptor({
    required TokenStorage tokenStorage,
    required SessionExpiredNotifier sessionExpiredNotifier,
    required Dio plainDio,
  }) : _tokenStorage = tokenStorage,
       _sessionExpiredNotifier = sessionExpiredNotifier,
       _plainDio = plainDio;

  final TokenStorage _tokenStorage;
  final SessionExpiredNotifier _sessionExpiredNotifier;
  final Dio _plainDio;

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    if (options.extra[skipAuthKey] != true) {
      final tokens = await _tokenStorage.read();
      if (tokens != null) {
        options.headers['Authorization'] = 'Bearer ${tokens.accessToken}';
      }
    }
    handler.next(options);
  }

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    final request = err.requestOptions;
    final isUnauthorized = err.response?.statusCode == 401;
    if (!isUnauthorized || request.extra[skipAuthKey] == true) {
      handler.next(err);
      return;
    }

    final tokens = await _tokenStorage.read();
    if (tokens == null) {
      handler.next(err);
      return;
    }

    var currentTokens = tokens;
    final sentHeader = request.headers['Authorization'];
    if (sentHeader == 'Bearer ${tokens.accessToken}') {
      final refreshed = await _refresh(tokens);
      if (refreshed == null) {
        handler.next(err);
        return;
      }
      currentTokens = refreshed;
    }

    await _retry(request, currentTokens, handler);
  }

  Future<AuthTokens?> _refresh(AuthTokens current) async {
    try {
      final response = await _plainDio.post<dynamic>(
        '/auth/refresh',
        data: {'refresh_token': current.refreshToken},
      );
      final body = response.data;
      final data = body is Map<String, dynamic> ? body['data'] : null;
      if (data is! Map<String, dynamic>) {
        return null;
      }
      final tokens = AuthTokens.fromJson(data);
      await _tokenStorage.save(tokens);
      return tokens;
    } on DioException catch (e) {
      if (e.response?.statusCode == 401) {
        await _expireSession();
      }
      return null;
    } catch (_) {
      return null;
    }
  }

  Future<void> _retry(
    RequestOptions request,
    AuthTokens tokens,
    ErrorInterceptorHandler handler,
  ) async {
    request.headers['Authorization'] = 'Bearer ${tokens.accessToken}';
    final data = request.data;
    if (data is FormData) {
      request.data = data.clone();
    }
    try {
      final response = await _plainDio.fetch<dynamic>(request);
      handler.resolve(response);
    } on DioException catch (e) {
      handler.next(e);
    }
  }

  Future<void> _expireSession() async {
    await _tokenStorage.clear();
    _sessionExpiredNotifier.notifyExpired();
  }
}
