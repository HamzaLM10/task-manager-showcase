import 'package:get_it/get_it.dart';

import '../../core/database/app_database.dart';
import '../../core/events/data_change_bus.dart';
import '../../core/network/api_client.dart';
import 'data/datasources/dashboard_local_data_source.dart';
import 'data/datasources/dashboard_remote_data_source.dart';
import 'data/repositories/dashboard_repository_impl.dart';
import 'domain/repositories/dashboard_repository.dart';
import 'domain/usecases/dashboard_use_cases.dart';
import 'presentation/cubit/dashboard_cubit.dart';

void registerDashboardDependencies(GetIt getIt) {
  getIt
    ..registerLazySingleton<DashboardRemoteDataSource>(
      () => DashboardRemoteDataSource(getIt<ApiClient>()),
    )
    ..registerLazySingleton<DashboardLocalDataSource>(
      () => DashboardLocalDataSource(getIt<AppDatabase>()),
    )
    ..registerLazySingleton<DashboardRepository>(
      () => DashboardRepositoryImpl(
        remote: getIt<DashboardRemoteDataSource>(),
        local: getIt<DashboardLocalDataSource>(),
      ),
    )
    ..registerLazySingleton<GetCachedDashboardUseCase>(
      () => GetCachedDashboardUseCase(getIt<DashboardRepository>()),
    )
    ..registerLazySingleton<GetDashboardStatisticsUseCase>(
      () => GetDashboardStatisticsUseCase(getIt<DashboardRepository>()),
    )
    ..registerLazySingleton<GetUpcomingTasksUseCase>(
      () => GetUpcomingTasksUseCase(getIt<DashboardRepository>()),
    )
    ..registerLazySingleton<GetUnreadNotificationsCountUseCase>(
      () => GetUnreadNotificationsCountUseCase(getIt<DashboardRepository>()),
    )
    // الـ Cubit factory: كل فتح للصفحة الرئيسية يبدأ بحالة نظيفة.
    ..registerFactory<DashboardCubit>(
      () => DashboardCubit(
        getCached: getIt<GetCachedDashboardUseCase>(),
        getStatistics: getIt<GetDashboardStatisticsUseCase>(),
        getUpcomingTasks: getIt<GetUpcomingTasksUseCase>(),
        getUnreadCount: getIt<GetUnreadNotificationsCountUseCase>(),
        changes: getIt<DataChangeBus>(),
      ),
    );
}