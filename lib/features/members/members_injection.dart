import 'package:get_it/get_it.dart';

import '../../core/database/app_database.dart';
import '../../core/network/api_client.dart';
import 'data/datasources/members_local_data_source.dart';
import 'data/datasources/members_remote_data_source.dart';
import 'data/repositories/invitations_repository_impl.dart';
import 'data/repositories/members_repository_impl.dart';
import 'data/repositories/positions_repository_impl.dart';
import 'domain/repositories/invitations_repository.dart';
import 'domain/repositories/members_repository.dart';
import 'domain/repositories/positions_repository.dart';
import 'domain/usecases/invitations_use_cases.dart';
import 'domain/usecases/members_use_cases.dart';
import 'domain/usecases/positions_use_cases.dart';
import 'presentation/cubit/invitations_cubit.dart';
import 'presentation/cubit/members_cubit.dart';
import 'presentation/cubit/positions_cubit.dart';

void registerMembersDependencies(GetIt getIt) {
  getIt
    ..registerLazySingleton<MembersRemoteDataSource>(
      () => MembersRemoteDataSource(getIt<ApiClient>()),
    )
    ..registerLazySingleton<MembersLocalDataSource>(
      () => MembersLocalDataSource(getIt<AppDatabase>()),
    )
    ..registerLazySingleton<MembersRepository>(
      () => MembersRepositoryImpl(
        remote: getIt<MembersRemoteDataSource>(),
        local: getIt<MembersLocalDataSource>(),
      ),
    )
    ..registerLazySingleton<PositionsRepository>(
      () => PositionsRepositoryImpl(
        remote: getIt<MembersRemoteDataSource>(),
        local: getIt<MembersLocalDataSource>(),
      ),
    )
    ..registerLazySingleton<InvitationsRepository>(
      () => InvitationsRepositoryImpl(
        remote: getIt<MembersRemoteDataSource>(),
        local: getIt<MembersLocalDataSource>(),
      ),
    )
    // Use cases: الأعضاء.
    ..registerLazySingleton<GetCachedMembersUseCase>(
      () => GetCachedMembersUseCase(getIt<MembersRepository>()),
    )
    ..registerLazySingleton<GetMembersUseCase>(
      () => GetMembersUseCase(getIt<MembersRepository>()),
    )
    ..registerLazySingleton<SetMemberPositionUseCase>(
      () => SetMemberPositionUseCase(getIt<MembersRepository>()),
    )
    ..registerLazySingleton<SetMemberActiveUseCase>(
      () => SetMemberActiveUseCase(getIt<MembersRepository>()),
    )
    ..registerLazySingleton<DeleteMemberUseCase>(
      () => DeleteMemberUseCase(getIt<MembersRepository>()),
    )
    // Use cases: المسميات.
    ..registerLazySingleton<GetCachedPositionsUseCase>(
      () => GetCachedPositionsUseCase(getIt<PositionsRepository>()),
    )
    ..registerLazySingleton<GetPositionsUseCase>(
      () => GetPositionsUseCase(getIt<PositionsRepository>()),
    )
    ..registerLazySingleton<CreatePositionUseCase>(
      () => CreatePositionUseCase(getIt<PositionsRepository>()),
    )
    ..registerLazySingleton<UpdatePositionUseCase>(
      () => UpdatePositionUseCase(getIt<PositionsRepository>()),
    )
    // Use cases: الدعوات.
    ..registerLazySingleton<GetCachedInvitationsUseCase>(
      () => GetCachedInvitationsUseCase(getIt<InvitationsRepository>()),
    )
    ..registerLazySingleton<GetInvitationsUseCase>(
      () => GetInvitationsUseCase(getIt<InvitationsRepository>()),
    )
    ..registerLazySingleton<SendInvitationUseCase>(
      () => SendInvitationUseCase(getIt<InvitationsRepository>()),
    )
    ..registerLazySingleton<RevokeInvitationUseCase>(
      () => RevokeInvitationUseCase(getIt<InvitationsRepository>()),
    )
    // الـ Cubits factory: كل فتح للصفحة يبدأ بحالة نظيفة.
    ..registerFactory<MembersCubit>(
      () => MembersCubit(
        getCached: getIt<GetCachedMembersUseCase>(),
        getMembers: getIt<GetMembersUseCase>(),
        setPosition: getIt<SetMemberPositionUseCase>(),
        setActive: getIt<SetMemberActiveUseCase>(),
        deleteMember: getIt<DeleteMemberUseCase>(),
      ),
    )
    ..registerFactory<PositionsCubit>(
      () => PositionsCubit(
        getCached: getIt<GetCachedPositionsUseCase>(),
        getPositions: getIt<GetPositionsUseCase>(),
        createPosition: getIt<CreatePositionUseCase>(),
        updatePosition: getIt<UpdatePositionUseCase>(),
      ),
    )
    ..registerFactory<InvitationsCubit>(
      () => InvitationsCubit(
        getCached: getIt<GetCachedInvitationsUseCase>(),
        getInvitations: getIt<GetInvitationsUseCase>(),
        sendInvitation: getIt<SendInvitationUseCase>(),
        revokeInvitation: getIt<RevokeInvitationUseCase>(),
      ),
    );
}
