import 'package:get_it/get_it.dart';

import '../../core/database/app_database.dart';
import '../../core/events/data_change_bus.dart';
import '../../core/network/api_client.dart';
import 'data/datasources/projects_local_data_source.dart';
import 'data/datasources/projects_remote_data_source.dart';
import 'data/repositories/projects_repository_impl.dart';
import 'domain/entities/project.dart';
import 'domain/repositories/projects_repository.dart';
import 'domain/usecases/projects_use_cases.dart';
import '../members/domain/usecases/members_use_cases.dart';
import 'presentation/cubit/project_details_cubit.dart';
import 'presentation/cubit/project_form_cubit.dart';
import 'presentation/cubit/projects_cubit.dart';

void registerProjectsDependencies(GetIt getIt) {
  getIt
    ..registerLazySingleton<ProjectsRemoteDataSource>(
      () => ProjectsRemoteDataSource(getIt<ApiClient>()),
    )
    ..registerLazySingleton<ProjectsLocalDataSource>(
      () => ProjectsLocalDataSource(getIt<AppDatabase>()),
    )
    ..registerLazySingleton<ProjectsRepository>(
      () => ProjectsRepositoryImpl(
        remote: getIt<ProjectsRemoteDataSource>(),
        local: getIt<ProjectsLocalDataSource>(),
        changes: getIt<DataChangeBus>(),
      ),
    )
    ..registerLazySingleton<GetCachedProjectsUseCase>(
      () => GetCachedProjectsUseCase(getIt<ProjectsRepository>()),
    )
    ..registerLazySingleton<GetProjectsUseCase>(
      () => GetProjectsUseCase(getIt<ProjectsRepository>()),
    )
    ..registerLazySingleton<GetProjectUseCase>(
      () => GetProjectUseCase(getIt<ProjectsRepository>()),
    )
    ..registerLazySingleton<GetProjectTasksUseCase>(
      () => GetProjectTasksUseCase(getIt<ProjectsRepository>()),
    )
    ..registerLazySingleton<GetProjectAttachmentsUseCase>(
      () => GetProjectAttachmentsUseCase(getIt<ProjectsRepository>()),
    )
    ..registerLazySingleton<CreateProjectUseCase>(
      () => CreateProjectUseCase(getIt<ProjectsRepository>()),
    )
    ..registerLazySingleton<UpdateProjectUseCase>(
      () => UpdateProjectUseCase(getIt<ProjectsRepository>()),
    )
    ..registerLazySingleton<DeleteProjectUseCase>(
      () => DeleteProjectUseCase(getIt<ProjectsRepository>()),
    )
    // Cubit كـ factory: كل فتح للصفحة يبدأ بحالة نظيفة.
    ..registerFactory<ProjectsCubit>(
      () => ProjectsCubit(
        getCached: getIt<GetCachedProjectsUseCase>(),
        getProjects: getIt<GetProjectsUseCase>(),
        changes: getIt<DataChangeBus>(),
      ),
    )
    ..registerFactory<ProjectFormCubit>(
      () => ProjectFormCubit(
        getCachedMembers: getIt<GetCachedMembersUseCase>(),
        getMembers: getIt<GetMembersUseCase>(),
        createProject: getIt<CreateProjectUseCase>(),
        updateProject: getIt<UpdateProjectUseCase>(),
      ),
    )
    // تفاصيل مشروع: المعامل الأول رقمه، والثاني نسخته من القائمة (إن وُجدت)
    // لعرضها فوراً قبل وصول الاستجابة.
    ..registerFactoryParam<ProjectDetailsCubit, int, Project?>(
      (projectId, initial) => ProjectDetailsCubit(
        projectId: projectId,
        initial: initial,
        getProject: getIt<GetProjectUseCase>(),
        getTasks: getIt<GetProjectTasksUseCase>(),
        getAttachments: getIt<GetProjectAttachmentsUseCase>(),
        deleteProject: getIt<DeleteProjectUseCase>(),
        changes: getIt<DataChangeBus>(),
      ),
    );
}
