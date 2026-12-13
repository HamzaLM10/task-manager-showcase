import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:get_it/get_it.dart';

import '../../core/auth/biometric_auth_service.dart';
import '../../core/auth/biometric_login_store.dart';
import '../../core/auth/session_expired_notifier.dart';
import '../../core/auth/token_storage.dart';
import '../../core/di/injection.dart';
import '../../core/network/api_client.dart';
import 'data/datasources/auth_remote_data_source.dart';
import 'data/datasources/login_throttle_local_data_source.dart';
import 'data/datasources/password_recovery_remote_data_source.dart';
import 'data/datasources/registration_remote_data_source.dart';
import 'data/repositories/auth_repository_impl.dart';
import 'data/repositories/login_throttle_repository_impl.dart';
import 'data/repositories/password_recovery_repository_impl.dart';
import 'data/repositories/registration_repository_impl.dart';
import 'domain/repositories/auth_repository.dart';
import 'domain/repositories/login_throttle_repository.dart';
import 'domain/repositories/password_recovery_repository.dart';
import 'domain/repositories/registration_repository.dart';
import 'domain/usecases/login_use_case.dart';
import 'domain/usecases/logout_use_case.dart';
import 'domain/usecases/refresh_tenant_use_case.dart';
import 'domain/usecases/request_recovery_options_use_case.dart';
import 'domain/usecases/resend_recovery_code_use_case.dart';
import 'domain/usecases/reset_password_use_case.dart';
import 'domain/usecases/restore_session_use_case.dart';
import 'domain/usecases/resend_registration_code_use_case.dart';
import 'domain/usecases/send_recovery_code_use_case.dart';
import 'domain/usecases/start_registration_use_case.dart';
import 'domain/usecases/verify_registration_use_case.dart';
import 'presentation/bloc/auth_bloc.dart';
import 'presentation/bloc/forgot_password_bloc.dart';
import 'presentation/bloc/registration_bloc.dart';
import '../../core/database/app_database.dart';
import '../../core/notifications/push_token_provider.dart';
import 'data/datasources/auth_local_data_source.dart';

const String plainApiClientName = 'plainApiClient';

void registerAuthDependencies(GetIt getIt) {
  getIt
    ..registerLazySingleton<ApiClient>(
      () => ApiClient(getIt<Dio>(instanceName: plainDioName)),
      instanceName: plainApiClientName,
    )
    ..registerLazySingleton<AuthRemoteDataSource>(
      () => AuthRemoteDataSource(
        authorizedApi: getIt<ApiClient>(),
        plainApi: getIt<ApiClient>(instanceName: plainApiClientName),
      ),
    )
    ..registerLazySingleton<AuthLocalDataSource>(
      () => AuthLocalDataSource(getIt<AppDatabase>()),
    )
    ..registerLazySingleton<LoginThrottleLocalDataSource>(
      () => LoginThrottleLocalDataSource(getIt<FlutterSecureStorage>()),
    )
    ..registerLazySingleton<LoginThrottleRepository>(
      () => LoginThrottleRepositoryImpl(
        local: getIt<LoginThrottleLocalDataSource>(),
      ),
    )
    ..registerLazySingleton<BiometricAuthService>(() => BiometricAuthService())
    ..registerLazySingleton<BiometricLoginStore>(
      () => BiometricLoginStore(getIt<FlutterSecureStorage>()),
    )
    ..registerLazySingleton<AuthRepository>(
      () => AuthRepositoryImpl(
        remote: getIt<AuthRemoteDataSource>(),
        local: getIt<AuthLocalDataSource>(),
        tokenStorage: getIt<TokenStorage>(),
        pushTokens: getIt.isRegistered<PushTokenProvider>()
            ? getIt<PushTokenProvider>()
            : null,
      ),
    )
    ..registerLazySingleton<LoginUseCase>(
      () => LoginUseCase(
        getIt<AuthRepository>(),
        getIt<LoginThrottleRepository>(),
      ),
    )
    ..registerLazySingleton<LogoutUseCase>(
      () => LogoutUseCase(getIt<AuthRepository>()),
    )
    ..registerLazySingleton<RestoreSessionUseCase>(
      () => RestoreSessionUseCase(getIt<AuthRepository>()),
    )
    ..registerLazySingleton<RefreshTenantUseCase>(
      () => RefreshTenantUseCase(getIt<AuthRepository>()),
    )
    // الجلسة حالة على مستوى التطبيق كله، لذلك AuthBloc واحد (singleton).
    ..registerLazySingleton<AuthBloc>(
      () => AuthBloc(
        login: getIt<LoginUseCase>(),
        logout: getIt<LogoutUseCase>(),
        restoreSession: getIt<RestoreSessionUseCase>(),
        refreshTenant: getIt<RefreshTenantUseCase>(),
        sessionExpiredNotifier: getIt<SessionExpiredNotifier>(),
        biometricLogin: getIt<BiometricLoginStore>(),
        biometrics: getIt<BiometricAuthService>(),
      ),
    );

  _registerRegistrationDependencies(getIt);
  _registerPasswordRecoveryDependencies(getIt);
}

void _registerRegistrationDependencies(GetIt getIt) {
  getIt
    ..registerLazySingleton<RegistrationRemoteDataSource>(
      () => RegistrationRemoteDataSource(
        plainApi: getIt<ApiClient>(instanceName: plainApiClientName),
      ),
    )
    ..registerLazySingleton<RegistrationRepository>(
      () => RegistrationRepositoryImpl(
        remote: getIt<RegistrationRemoteDataSource>(),
      ),
    )
    ..registerLazySingleton<StartRegistrationUseCase>(
      () => StartRegistrationUseCase(getIt<RegistrationRepository>()),
    )
    ..registerLazySingleton<VerifyRegistrationUseCase>(
      () => VerifyRegistrationUseCase(getIt<RegistrationRepository>()),
    )
    ..registerLazySingleton<ResendRegistrationCodeUseCase>(
      () => ResendRegistrationCodeUseCase(getIt<RegistrationRepository>()),
    )
    // الـ Bloc هنا factory: كل فتح لشاشة التسجيل يبدأ بحالة نظيفة.
    ..registerFactory<RegistrationBloc>(
      () => RegistrationBloc(
        start: getIt<StartRegistrationUseCase>(),
        verify: getIt<VerifyRegistrationUseCase>(),
        resend: getIt<ResendRegistrationCodeUseCase>(),
      ),
    );
}

void _registerPasswordRecoveryDependencies(GetIt getIt) {
  getIt
    ..registerLazySingleton<PasswordRecoveryRemoteDataSource>(
      () => PasswordRecoveryRemoteDataSource(
        plainApi: getIt<ApiClient>(instanceName: plainApiClientName),
      ),
    )
    ..registerLazySingleton<PasswordRecoveryRepository>(
      () => PasswordRecoveryRepositoryImpl(
        remote: getIt<PasswordRecoveryRemoteDataSource>(),
      ),
    )
    ..registerLazySingleton<RequestRecoveryOptionsUseCase>(
      () => RequestRecoveryOptionsUseCase(getIt<PasswordRecoveryRepository>()),
    )
    ..registerLazySingleton<SendRecoveryCodeUseCase>(
      () => SendRecoveryCodeUseCase(getIt<PasswordRecoveryRepository>()),
    )
    ..registerLazySingleton<ResendRecoveryCodeUseCase>(
      () => ResendRecoveryCodeUseCase(getIt<PasswordRecoveryRepository>()),
    )
    ..registerLazySingleton<ResetPasswordUseCase>(
      () => ResetPasswordUseCase(
        getIt<PasswordRecoveryRepository>(),
        getIt<LoginThrottleRepository>(),
      ),
    )
    // كل فتح لشاشة الاستعادة يبدأ بحالة نظيفة.
    ..registerFactory<ForgotPasswordBloc>(
      () => ForgotPasswordBloc(
        requestOptions: getIt<RequestRecoveryOptionsUseCase>(),
        sendCode: getIt<SendRecoveryCodeUseCase>(),
        resend: getIt<ResendRecoveryCodeUseCase>(),
        reset: getIt<ResetPasswordUseCase>(),
      ),
    );
}
