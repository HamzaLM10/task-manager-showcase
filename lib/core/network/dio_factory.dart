import 'package:dio/dio.dart';

import '../auth/session_expired_notifier.dart';
import '../auth/token_storage.dart';
import '../config/app_config.dart';
import 'auth_interceptor.dart';

Dio createPlainDio(AppConfig config) {
  final dio = Dio(
    BaseOptions(
      baseUrl: config.baseUrl,
      connectTimeout: const Duration(seconds: 20),
      sendTimeout: const Duration(seconds: 30),
      receiveTimeout: const Duration(seconds: 30),
      headers: const {'Accept': 'application/json'},
    ),
  );

  if (!config.isProduction) {
    dio.interceptors.add(
      LogInterceptor(requestHeader: false, responseHeader: false),
    );
  }

  return dio;
}

Dio createAuthorizedDio(
  AppConfig config, {
  required TokenStorage tokenStorage,
  required SessionExpiredNotifier sessionExpiredNotifier,
  required Dio plainDio,
}) {
  final dio = createPlainDio(config);
  dio.interceptors.insert(
    0,
    AuthInterceptor(
      tokenStorage: tokenStorage,
      sessionExpiredNotifier: sessionExpiredNotifier,
      plainDio: plainDio,
    ),
  );
  return dio;
}