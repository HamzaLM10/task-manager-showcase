import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:get_it/get_it.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../l10n/app_localizations.dart';
import '../auth/session_expired_notifier.dart';
import '../auth/token_storage.dart';
import '../config/app_config.dart';
import '../database/app_database.dart';
import '../events/data_change_bus.dart';
import '../files/attachment_file_cache.dart';
import '../localization/locale_cubit.dart';
import '../network/api_client.dart';
import '../network/dio_factory.dart';
import '../notifications/push_service.dart';
import '../notifications/push_token_provider.dart';
import '../notifications/unread_badge_cubit.dart';
import '../theme/theme_cubit.dart';

final GetIt getIt = GetIt.instance;

final String plainDioName = 'plainDio';

Future<void> configureDependencies(AppConfig config) async {
  final preferences = await SharedPreferences.getInstance();

  getIt
    ..registerSingleton<AppConfig>(config)
    ..registerSingleton<SharedPreferences>(preferences)
    ..registerSingleton<ThemeCubit>(ThemeCubit(preferences))
    ..registerSingleton<LocaleCubit>(
      LocaleCubit(
        preferences,
        supportedCodes: AppLocalizations.supportedLocales
            .map((locale) => locale.languageCode)
            .toSet(),
      ),
    )
    ..registerSingleton<FlutterSecureStorage>(const FlutterSecureStorage())
    ..registerSingleton<TokenStorage>(
      TokenStorage(getIt<FlutterSecureStorage>()),
    )
    ..registerSingleton<SessionExpiredNotifier>(SessionExpiredNotifier())
    ..registerSingleton<DataChangeBus>(DataChangeBus())
    ..registerSingleton<UnreadBadgeCubit>(UnreadBadgeCubit())
    ..registerLazySingleton<AppDatabase>(
      () => AppDatabase(),
      dispose: (database) => database.close(),
    )
    ..registerLazySingleton<Dio>(
      () => createPlainDio(getIt<AppConfig>()),
      instanceName: plainDioName,
    )
    ..registerLazySingleton<Dio>(
      () => createAuthorizedDio(
        getIt<AppConfig>(),
        tokenStorage: getIt<TokenStorage>(),
        sessionExpiredNotifier: getIt<SessionExpiredNotifier>(),
        plainDio: getIt<Dio>(instanceName: plainDioName),
      ),
    )
    ..registerLazySingleton<ApiClient>(() => ApiClient(getIt<Dio>()))
    ..registerLazySingleton<PushService>(() => PushService(getIt<ApiClient>()))
    ..registerLazySingleton<PushTokenProvider>(() => getIt<PushService>())
    ..registerLazySingleton<AttachmentFileCache>(
      () => AttachmentFileCache(
        authorizedDio: getIt<Dio>(),
        plainDio: getIt<Dio>(instanceName: plainDioName),
        apiHost: Uri.parse(getIt<AppConfig>().baseUrl).host,
      ),
    );
}