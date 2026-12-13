import 'package:get_it/get_it.dart';

import '../../core/network/api_client.dart';
import 'data/datasources/audit_logs_remote_data_source.dart';
import 'data/repositories/audit_logs_repository_impl.dart';
import 'domain/repositories/audit_logs_repository.dart';
import 'domain/usecases/audit_logs_use_cases.dart';
import 'presentation/cubit/audit_logs_cubit.dart';

void registerAuditLogsDependencies(GetIt getIt) {
  getIt
    ..registerLazySingleton<AuditLogsRemoteDataSource>(
      () => AuditLogsRemoteDataSource(getIt<ApiClient>()),
    )
    ..registerLazySingleton<AuditLogsRepository>(
      () => AuditLogsRepositoryImpl(
        remote: getIt<AuditLogsRemoteDataSource>(),
      ),
    )
    ..registerLazySingleton<GetAuditLogsUseCase>(
      () => GetAuditLogsUseCase(getIt<AuditLogsRepository>()),
    )
    ..registerFactory<AuditLogsCubit>(
      () => AuditLogsCubit(getIt<GetAuditLogsUseCase>()),
    );
}
