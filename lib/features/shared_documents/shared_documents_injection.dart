import 'package:get_it/get_it.dart';

import '../../core/database/app_database.dart';
import '../../core/events/data_change_bus.dart';
import '../../core/network/api_client.dart';
import '../members/domain/usecases/members_use_cases.dart';
import 'data/datasources/shared_documents_local_data_source.dart';
import 'data/datasources/shared_documents_remote_data_source.dart';
import 'data/repositories/shared_documents_repository_impl.dart';
import 'domain/entities/shared_document.dart';
import 'domain/repositories/shared_documents_repository.dart';
import 'domain/usecases/shared_documents_use_cases.dart';
import 'presentation/cubit/shared_document_details_cubit.dart';
import 'presentation/cubit/shared_document_form_cubit.dart';
import 'presentation/cubit/shared_documents_cubit.dart';

/// يجب استدعاؤها من main.dart بعد registerMembersDependencies (تعتمد على
/// use cases الأعضاء).
void registerSharedDocumentsDependencies(GetIt getIt) {
  getIt
    ..registerLazySingleton<SharedDocumentsRemoteDataSource>(
      () => SharedDocumentsRemoteDataSource(getIt<ApiClient>()),
    )
    ..registerLazySingleton<SharedDocumentsLocalDataSource>(
      () => SharedDocumentsLocalDataSource(getIt<AppDatabase>()),
    )
    ..registerLazySingleton<SharedDocumentsRepository>(
      () => SharedDocumentsRepositoryImpl(
        remote: getIt<SharedDocumentsRemoteDataSource>(),
        local: getIt<SharedDocumentsLocalDataSource>(),
        changes: getIt<DataChangeBus>(),
      ),
    )
    ..registerLazySingleton<GetCachedSharedDocumentsUseCase>(
      () => GetCachedSharedDocumentsUseCase(getIt<SharedDocumentsRepository>()),
    )
    ..registerLazySingleton<GetSharedDocumentsUseCase>(
      () => GetSharedDocumentsUseCase(getIt<SharedDocumentsRepository>()),
    )
    ..registerLazySingleton<GetSharedDocumentUseCase>(
      () => GetSharedDocumentUseCase(getIt<SharedDocumentsRepository>()),
    )
    ..registerLazySingleton<CreateSharedDocumentUseCase>(
      () => CreateSharedDocumentUseCase(getIt<SharedDocumentsRepository>()),
    )
    ..registerLazySingleton<UpdateSharedDocumentUseCase>(
      () => UpdateSharedDocumentUseCase(getIt<SharedDocumentsRepository>()),
    )
    ..registerLazySingleton<DeleteSharedDocumentUseCase>(
      () => DeleteSharedDocumentUseCase(getIt<SharedDocumentsRepository>()),
    )
    ..registerFactory<SharedDocumentsCubit>(
      () => SharedDocumentsCubit(
        getCached: getIt<GetCachedSharedDocumentsUseCase>(),
        getDocuments: getIt<GetSharedDocumentsUseCase>(),
        changes: getIt<DataChangeBus>(),
      ),
    )
    ..registerFactoryParam<SharedDocumentDetailsCubit, int, SharedDocument?>(
      (id, initial) => SharedDocumentDetailsCubit(
        documentId: id,
        initial: initial,
        getDocument: getIt<GetSharedDocumentUseCase>(),
        deleteDocument: getIt<DeleteSharedDocumentUseCase>(),
        changes: getIt<DataChangeBus>(),
      ),
    )
    ..registerFactory<SharedDocumentFormCubit>(
      () => SharedDocumentFormCubit(
        getCachedMembers: getIt<GetCachedMembersUseCase>(),
        getMembers: getIt<GetMembersUseCase>(),
        createDocument: getIt<CreateSharedDocumentUseCase>(),
        updateDocument: getIt<UpdateSharedDocumentUseCase>(),
      ),
    );
}
