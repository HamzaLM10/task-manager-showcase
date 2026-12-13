import 'package:get_it/get_it.dart';

import '../../core/database/app_database.dart';
import '../../core/events/data_change_bus.dart';
import '../../core/network/api_client.dart';
import 'data/datasources/archive_local_data_source.dart';
import 'data/datasources/archive_remote_data_source.dart';
import 'data/repositories/archive_repository_impl.dart';
import 'domain/entities/archive_document.dart';
import 'domain/repositories/archive_repository.dart';
import 'domain/usecases/archive_use_cases.dart';
import 'presentation/cubit/archive_categories_cubit.dart';
import 'presentation/cubit/archive_details_cubit.dart';
import 'presentation/cubit/archive_documents_cubit.dart';
import 'presentation/cubit/archive_form_cubit.dart';
import 'presentation/cubit/archive_trash_cubit.dart';

/// يجب استدعاؤها من main.dart (لا تعتمد على features أخرى).
void registerArchiveDependencies(GetIt getIt) {
  getIt
    ..registerLazySingleton<ArchiveRemoteDataSource>(
      () => ArchiveRemoteDataSource(getIt<ApiClient>()),
    )
    ..registerLazySingleton<ArchiveLocalDataSource>(
      () => ArchiveLocalDataSource(getIt<AppDatabase>()),
    )
    ..registerLazySingleton<ArchiveRepository>(
      () => ArchiveRepositoryImpl(
        remote: getIt<ArchiveRemoteDataSource>(),
        local: getIt<ArchiveLocalDataSource>(),
        changes: getIt<DataChangeBus>(),
      ),
    )
    ..registerLazySingleton<GetCachedArchiveDocumentsUseCase>(
      () => GetCachedArchiveDocumentsUseCase(getIt<ArchiveRepository>()),
    )
    ..registerLazySingleton<GetArchiveDocumentsUseCase>(
      () => GetArchiveDocumentsUseCase(getIt<ArchiveRepository>()),
    )
    ..registerLazySingleton<GetArchiveDocumentUseCase>(
      () => GetArchiveDocumentUseCase(getIt<ArchiveRepository>()),
    )
    ..registerLazySingleton<CreateArchiveDocumentUseCase>(
      () => CreateArchiveDocumentUseCase(getIt<ArchiveRepository>()),
    )
    ..registerLazySingleton<UpdateArchiveDocumentUseCase>(
      () => UpdateArchiveDocumentUseCase(getIt<ArchiveRepository>()),
    )
    ..registerLazySingleton<DeleteArchiveDocumentUseCase>(
      () => DeleteArchiveDocumentUseCase(getIt<ArchiveRepository>()),
    )
    ..registerLazySingleton<GetArchiveTrashUseCase>(
      () => GetArchiveTrashUseCase(getIt<ArchiveRepository>()),
    )
    ..registerLazySingleton<RestoreArchiveDocumentUseCase>(
      () => RestoreArchiveDocumentUseCase(getIt<ArchiveRepository>()),
    )
    ..registerLazySingleton<GetCachedArchiveCategoriesUseCase>(
      () => GetCachedArchiveCategoriesUseCase(getIt<ArchiveRepository>()),
    )
    ..registerLazySingleton<GetArchiveCategoriesUseCase>(
      () => GetArchiveCategoriesUseCase(getIt<ArchiveRepository>()),
    )
    ..registerLazySingleton<CreateArchiveCategoryUseCase>(
      () => CreateArchiveCategoryUseCase(getIt<ArchiveRepository>()),
    )
    ..registerLazySingleton<UpdateArchiveCategoryUseCase>(
      () => UpdateArchiveCategoryUseCase(getIt<ArchiveRepository>()),
    )
    ..registerLazySingleton<DeleteArchiveCategoryUseCase>(
      () => DeleteArchiveCategoryUseCase(getIt<ArchiveRepository>()),
    )
    ..registerFactory<ArchiveDocumentsCubit>(
      () => ArchiveDocumentsCubit(
        getCached: getIt<GetCachedArchiveDocumentsUseCase>(),
        getDocuments: getIt<GetArchiveDocumentsUseCase>(),
        changes: getIt<DataChangeBus>(),
      ),
    )
    ..registerFactory<ArchiveCategoriesCubit>(
      () => ArchiveCategoriesCubit(
        getCached: getIt<GetCachedArchiveCategoriesUseCase>(),
        getCategories: getIt<GetArchiveCategoriesUseCase>(),
        createCategory: getIt<CreateArchiveCategoryUseCase>(),
        updateCategory: getIt<UpdateArchiveCategoryUseCase>(),
        deleteCategory: getIt<DeleteArchiveCategoryUseCase>(),
        changes: getIt<DataChangeBus>(),
      ),
    )
    ..registerFactory<ArchiveTrashCubit>(
      () => ArchiveTrashCubit(
        getTrash: getIt<GetArchiveTrashUseCase>(),
        restoreDocument: getIt<RestoreArchiveDocumentUseCase>(),
        changes: getIt<DataChangeBus>(),
      ),
    )
    ..registerFactoryParam<ArchiveDetailsCubit, int, ArchiveDocument?>(
      (id, initial) => ArchiveDetailsCubit(
        documentId: id,
        initial: initial,
        getDocument: getIt<GetArchiveDocumentUseCase>(),
        deleteDocument: getIt<DeleteArchiveDocumentUseCase>(),
        changes: getIt<DataChangeBus>(),
      ),
    )
    ..registerFactory<ArchiveFormCubit>(
      () => ArchiveFormCubit(
        getCachedCategories: getIt<GetCachedArchiveCategoriesUseCase>(),
        getCategories: getIt<GetArchiveCategoriesUseCase>(),
        createCategory: getIt<CreateArchiveCategoryUseCase>(),
        createDocument: getIt<CreateArchiveDocumentUseCase>(),
        updateDocument: getIt<UpdateArchiveDocumentUseCase>(),
      ),
    );
}
