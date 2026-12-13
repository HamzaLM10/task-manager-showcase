import 'package:get_it/get_it.dart';

import '../../core/database/app_database.dart';
import '../../core/events/data_change_bus.dart';
import '../../core/network/api_client.dart';
import 'data/datasources/tasks_local_data_source.dart';
import 'data/datasources/tasks_remote_data_source.dart';
import 'data/repositories/tasks_repository_impl.dart';
import 'domain/repositories/tasks_repository.dart';
import 'domain/usecases/tasks_use_cases.dart';
import '../members/domain/usecases/members_use_cases.dart';
import 'domain/entities/task.dart';
import 'presentation/cubit/task_details_cubit.dart';
import 'presentation/cubit/task_form_cubit.dart';
import 'presentation/cubit/tasks_cubit.dart';

void registerTasksDependencies(GetIt getIt) {
  getIt
    ..registerLazySingleton<TasksRemoteDataSource>(
      () => TasksRemoteDataSource(getIt<ApiClient>()),
    )
    ..registerLazySingleton<TasksLocalDataSource>(
      () => TasksLocalDataSource(getIt<AppDatabase>()),
    )
    ..registerLazySingleton<TasksRepository>(
      () => TasksRepositoryImpl(
        remote: getIt<TasksRemoteDataSource>(),
        local: getIt<TasksLocalDataSource>(),
        changes: getIt<DataChangeBus>(),
      ),
    )
    ..registerLazySingleton<GetCachedTasksUseCase>(
      () => GetCachedTasksUseCase(getIt<TasksRepository>()),
    )
    ..registerLazySingleton<GetTasksUseCase>(
      () => GetTasksUseCase(getIt<TasksRepository>()),
    )
    ..registerLazySingleton<GetTaskUseCase>(
      () => GetTaskUseCase(getIt<TasksRepository>()),
    )
    ..registerLazySingleton<GetTaskAttachmentsUseCase>(
      () => GetTaskAttachmentsUseCase(getIt<TasksRepository>()),
    )
    ..registerLazySingleton<CreateTaskUseCase>(
      () => CreateTaskUseCase(getIt<TasksRepository>()),
    )
    ..registerLazySingleton<UpdateTaskUseCase>(
      () => UpdateTaskUseCase(getIt<TasksRepository>()),
    )
    ..registerLazySingleton<DeleteTaskUseCase>(
      () => DeleteTaskUseCase(getIt<TasksRepository>()),
    )
    // Cubit كـ factory: كل فتح للصفحة يبدأ بحالة نظيفة.
    ..registerFactory<TasksCubit>(
      () => TasksCubit(
        getCached: getIt<GetCachedTasksUseCase>(),
        getTasks: getIt<GetTasksUseCase>(),
        changes: getIt<DataChangeBus>(),
      ),
    )
    // تفاصيل مهمة: المعامل الأول رقمها، والثاني نسختها من القائمة (إن وُجدت)
    // لعرضها فوراً قبل وصول الاستجابة.
    ..registerFactoryParam<TaskDetailsCubit, int, Task?>(
      (taskId, initial) => TaskDetailsCubit(
        taskId: taskId,
        initial: initial,
        getTask: getIt<GetTaskUseCase>(),
        getAttachments: getIt<GetTaskAttachmentsUseCase>(),
        deleteTask: getIt<DeleteTaskUseCase>(),
        changes: getIt<DataChangeBus>(),
      ),
    )
    ..registerFactory<TaskFormCubit>(
      () => TaskFormCubit(
        getCachedMembers: getIt<GetCachedMembersUseCase>(),
        getMembers: getIt<GetMembersUseCase>(),
        createTask: getIt<CreateTaskUseCase>(),
        updateTask: getIt<UpdateTaskUseCase>(),
      ),
    );
}
