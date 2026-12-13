import 'package:get_it/get_it.dart';

import '../../core/database/app_database.dart';
import '../../core/events/data_change_bus.dart';
import '../../core/network/api_client.dart';
import '../../core/notifications/push_service.dart';
import '../../core/notifications/unread_badge_cubit.dart';
import '../auth/presentation/bloc/auth_bloc.dart';
import 'data/datasources/notifications_local_data_source.dart';
import 'data/datasources/notifications_remote_data_source.dart';
import 'data/repositories/notifications_repository_impl.dart';
import 'domain/repositories/notifications_repository.dart';
import 'domain/usecases/notifications_use_cases.dart';
import 'notifications_sync.dart';
import 'presentation/cubit/notifications_cubit.dart';

void registerNotificationsDependencies(GetIt getIt) {
  getIt
    ..registerLazySingleton<NotificationsRemoteDataSource>(
      () => NotificationsRemoteDataSource(getIt<ApiClient>()),
    )
    ..registerLazySingleton<NotificationsLocalDataSource>(
      () => NotificationsLocalDataSource(getIt<AppDatabase>()),
    )
    ..registerLazySingleton<NotificationsRepository>(
      () => NotificationsRepositoryImpl(
        remote: getIt<NotificationsRemoteDataSource>(),
        local: getIt<NotificationsLocalDataSource>(),
      ),
    )
    ..registerLazySingleton<GetCachedNotificationsUseCase>(
      () => GetCachedNotificationsUseCase(getIt<NotificationsRepository>()),
    )
    ..registerLazySingleton<GetNotificationsPageUseCase>(
      () => GetNotificationsPageUseCase(getIt<NotificationsRepository>()),
    )
    ..registerLazySingleton<MarkNotificationReadUseCase>(
      () => MarkNotificationReadUseCase(getIt<NotificationsRepository>()),
    )
    ..registerLazySingleton<MarkAllNotificationsReadUseCase>(
      () => MarkAllNotificationsReadUseCase(getIt<NotificationsRepository>()),
    )
    ..registerLazySingleton<GetNotificationsUnreadCountUseCase>(
      () => GetNotificationsUnreadCountUseCase(
        getIt<NotificationsRepository>(),
      ),
    )
    // Cubit factory: كل فتح للصفحة يبدأ بحالة نظيفة (الكاش يملأها فوراً).
    ..registerFactory<NotificationsCubit>(
      () => NotificationsCubit(
        getCached: getIt<GetCachedNotificationsUseCase>(),
        getPage: getIt<GetNotificationsPageUseCase>(),
        markRead: getIt<MarkNotificationReadUseCase>(),
        markAllRead: getIt<MarkAllNotificationsReadUseCase>(),
        getUnreadCount: getIt<GetNotificationsUnreadCountUseCase>(),
        badge: getIt<UnreadBadgeCubit>(),
        changes: getIt<DataChangeBus>(),
      ),
    )
    // يربط الجرس والـ push بحالة الدخول ودورة حياة التطبيق (يبدأه main.dart).
    ..registerLazySingleton<NotificationsSync>(
      () => NotificationsSync(
        auth: getIt<AuthBloc>(),
        badge: getIt<UnreadBadgeCubit>(),
        getUnreadCount: getIt<GetNotificationsUnreadCountUseCase>(),
        push: getIt<PushService>(),
      ),
    );
}
