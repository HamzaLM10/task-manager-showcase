import 'package:get_it/get_it.dart';

import '../../core/database/app_database.dart';
import '../../core/events/data_change_bus.dart';
import '../../core/network/api_client.dart';
import '../members/domain/usecases/members_use_cases.dart';
import 'data/datasources/announcements_local_data_source.dart';
import 'data/datasources/announcements_remote_data_source.dart';
import 'data/repositories/announcements_repository_impl.dart';
import 'domain/entities/announcement.dart';
import 'domain/repositories/announcements_repository.dart';
import 'domain/usecases/announcements_use_cases.dart';
import 'presentation/cubit/announcement_details_cubit.dart';
import 'presentation/cubit/announcement_form_cubit.dart';
import 'presentation/cubit/announcements_cubit.dart';

/// يجب استدعاؤها من main.dart بعد registerMembersDependencies (تعتمد على
/// use cases الأعضاء).
void registerAnnouncementsDependencies(GetIt getIt) {
  getIt
    ..registerLazySingleton<AnnouncementsRemoteDataSource>(
      () => AnnouncementsRemoteDataSource(getIt<ApiClient>()),
    )
    ..registerLazySingleton<AnnouncementsLocalDataSource>(
      () => AnnouncementsLocalDataSource(getIt<AppDatabase>()),
    )
    ..registerLazySingleton<AnnouncementsRepository>(
      () => AnnouncementsRepositoryImpl(
        remote: getIt<AnnouncementsRemoteDataSource>(),
        local: getIt<AnnouncementsLocalDataSource>(),
        changes: getIt<DataChangeBus>(),
      ),
    )
    ..registerLazySingleton<GetCachedAnnouncementsUseCase>(
      () => GetCachedAnnouncementsUseCase(getIt<AnnouncementsRepository>()),
    )
    ..registerLazySingleton<GetAnnouncementsUseCase>(
      () => GetAnnouncementsUseCase(getIt<AnnouncementsRepository>()),
    )
    ..registerLazySingleton<GetAnnouncementUseCase>(
      () => GetAnnouncementUseCase(getIt<AnnouncementsRepository>()),
    )
    ..registerLazySingleton<GetAnnouncementRecipientsUseCase>(
      () => GetAnnouncementRecipientsUseCase(getIt<AnnouncementsRepository>()),
    )
    ..registerLazySingleton<CreateAnnouncementUseCase>(
      () => CreateAnnouncementUseCase(getIt<AnnouncementsRepository>()),
    )
    ..registerLazySingleton<UpdateAnnouncementUseCase>(
      () => UpdateAnnouncementUseCase(getIt<AnnouncementsRepository>()),
    )
    ..registerLazySingleton<DeleteAnnouncementUseCase>(
      () => DeleteAnnouncementUseCase(getIt<AnnouncementsRepository>()),
    )
    ..registerFactory<AnnouncementsCubit>(
      () => AnnouncementsCubit(
        getCached: getIt<GetCachedAnnouncementsUseCase>(),
        getAnnouncements: getIt<GetAnnouncementsUseCase>(),
        changes: getIt<DataChangeBus>(),
      ),
    )
    ..registerFactoryParam<AnnouncementDetailsCubit, int, Announcement?>(
      (id, initial) => AnnouncementDetailsCubit(
        announcementId: id,
        initial: initial,
        getAnnouncement: getIt<GetAnnouncementUseCase>(),
        getRecipients: getIt<GetAnnouncementRecipientsUseCase>(),
        deleteAnnouncement: getIt<DeleteAnnouncementUseCase>(),
        changes: getIt<DataChangeBus>(),
      ),
    )
    ..registerFactory<AnnouncementFormCubit>(
      () => AnnouncementFormCubit(
        getCachedMembers: getIt<GetCachedMembersUseCase>(),
        getMembers: getIt<GetMembersUseCase>(),
        createAnnouncement: getIt<CreateAnnouncementUseCase>(),
        updateAnnouncement: getIt<UpdateAnnouncementUseCase>(),
      ),
    );
}
