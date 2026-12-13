import 'package:get_it/get_it.dart';

import '../../core/database/app_database.dart';
import '../../core/network/api_client.dart';
import 'data/datasources/work_reports_local_data_source.dart';
import 'data/datasources/work_reports_remote_data_source.dart';
import 'data/repositories/work_reports_repository_impl.dart';
import 'domain/entities/work_report.dart';
import 'domain/repositories/work_reports_repository.dart';
import 'domain/usecases/work_reports_use_cases.dart';
import 'presentation/cubit/work_report_details_cubit.dart';
import 'presentation/cubit/work_reports_cubit.dart';

/// يجب استدعاؤها من main.dart (بعد registerCommentsDependencies لأن تفاصيل
/// التقرير تستعمل CommentsCubit).
void registerWorkReportsDependencies(GetIt getIt) {
  getIt
    ..registerLazySingleton<WorkReportsRemoteDataSource>(
      () => WorkReportsRemoteDataSource(getIt<ApiClient>()),
    )
    ..registerLazySingleton<WorkReportsLocalDataSource>(
      () => WorkReportsLocalDataSource(getIt<AppDatabase>()),
    )
    ..registerLazySingleton<WorkReportsRepository>(
      () => WorkReportsRepositoryImpl(
        remote: getIt<WorkReportsRemoteDataSource>(),
        local: getIt<WorkReportsLocalDataSource>(),
      ),
    )
    ..registerLazySingleton<GetCachedWorkReportsUseCase>(
      () => GetCachedWorkReportsUseCase(getIt<WorkReportsRepository>()),
    )
    ..registerLazySingleton<GetWorkReportsUseCase>(
      () => GetWorkReportsUseCase(getIt<WorkReportsRepository>()),
    )
    ..registerLazySingleton<GetWorkReportUseCase>(
      () => GetWorkReportUseCase(getIt<WorkReportsRepository>()),
    )
    ..registerFactory<WorkReportsCubit>(
      () => WorkReportsCubit(
        getCached: getIt<GetCachedWorkReportsUseCase>(),
        getReports: getIt<GetWorkReportsUseCase>(),
      ),
    )
    ..registerFactoryParam<WorkReportDetailsCubit, int, WorkReport?>(
      (id, initial) => WorkReportDetailsCubit(
        reportId: id,
        initial: initial,
        getReport: getIt<GetWorkReportUseCase>(),
      ),
    );
}
