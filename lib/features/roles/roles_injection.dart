import 'package:get_it/get_it.dart';

import '../../core/database/app_database.dart';
import '../../core/events/data_change_bus.dart';
import '../../core/network/api_client.dart';
import '../members/domain/usecases/members_use_cases.dart';
import 'data/datasources/roles_local_data_source.dart';
import 'data/datasources/roles_remote_data_source.dart';
import 'data/repositories/roles_repository_impl.dart';
import 'domain/repositories/roles_repository.dart';
import 'domain/usecases/roles_use_cases.dart';
import 'presentation/cubit/member_roles_cubit.dart';
import 'presentation/cubit/role_assign_cubit.dart';
import 'presentation/cubit/role_details_cubit.dart';
import 'presentation/cubit/role_form_cubit.dart';
import 'presentation/cubit/roles_cubit.dart';

/// يجب استدعاؤها من main.dart بعد registerMembersDependencies (تعتمد على
/// GetMembersUseCase).
void registerRolesDependencies(GetIt getIt) {
  getIt
    ..registerLazySingleton<RolesRemoteDataSource>(
      () => RolesRemoteDataSource(getIt<ApiClient>()),
    )
    ..registerLazySingleton<RolesLocalDataSource>(
      () => RolesLocalDataSource(getIt<AppDatabase>()),
    )
    ..registerLazySingleton<RolesRepository>(
      () => RolesRepositoryImpl(
        remote: getIt<RolesRemoteDataSource>(),
        local: getIt<RolesLocalDataSource>(),
        changes: getIt<DataChangeBus>(),
      ),
    )
    ..registerLazySingleton<GetCachedRolesUseCase>(
      () => GetCachedRolesUseCase(getIt<RolesRepository>()),
    )
    ..registerLazySingleton<GetRolesUseCase>(
      () => GetRolesUseCase(getIt<RolesRepository>()),
    )
    ..registerLazySingleton<GetCachedPermissionCatalogUseCase>(
      () => GetCachedPermissionCatalogUseCase(getIt<RolesRepository>()),
    )
    ..registerLazySingleton<GetPermissionCatalogUseCase>(
      () => GetPermissionCatalogUseCase(getIt<RolesRepository>()),
    )
    ..registerLazySingleton<SaveRoleUseCase>(
      () => SaveRoleUseCase(getIt<RolesRepository>()),
    )
    ..registerLazySingleton<DeleteRoleUseCase>(
      () => DeleteRoleUseCase(getIt<RolesRepository>()),
    )
    ..registerLazySingleton<GetMemberAccessUseCase>(
      () => GetMemberAccessUseCase(getIt<RolesRepository>()),
    )
    ..registerLazySingleton<SetMemberRolesUseCase>(
      () => SetMemberRolesUseCase(getIt<RolesRepository>()),
    )
    ..registerLazySingleton<GetRoleAssignmentsUseCase>(
      () => GetRoleAssignmentsUseCase(getIt<RolesRepository>()),
    )
    ..registerFactory<RolesCubit>(
      () => RolesCubit(
        getCached: getIt<GetCachedRolesUseCase>(),
        getRoles: getIt<GetRolesUseCase>(),
        deleteRole: getIt<DeleteRoleUseCase>(),
        changes: getIt<DataChangeBus>(),
      ),
    )
    ..registerFactoryParam<RoleDetailsCubit, int, void>(
      (roleId, _) => RoleDetailsCubit(
        roleId: roleId,
        getRoles: getIt<GetRolesUseCase>(),
        getCachedCatalog: getIt<GetCachedPermissionCatalogUseCase>(),
        getCatalog: getIt<GetPermissionCatalogUseCase>(),
        getMembers: getIt<GetMembersUseCase>(),
        getAssignments: getIt<GetRoleAssignmentsUseCase>(),
        deleteRole: getIt<DeleteRoleUseCase>(),
        changes: getIt<DataChangeBus>(),
      ),
    )
    ..registerFactory<RoleFormCubit>(
      () => RoleFormCubit(
        getCachedCatalog: getIt<GetCachedPermissionCatalogUseCase>(),
        getCatalog: getIt<GetPermissionCatalogUseCase>(),
        getCachedRoles: getIt<GetCachedRolesUseCase>(),
        getRoles: getIt<GetRolesUseCase>(),
        saveRole: getIt<SaveRoleUseCase>(),
      ),
    )
    ..registerFactoryParam<RoleAssignCubit, int, void>(
      (roleId, _) => RoleAssignCubit(
        roleId: roleId,
        getMembers: getIt<GetMembersUseCase>(),
        getAssignments: getIt<GetRoleAssignmentsUseCase>(),
        getAccess: getIt<GetMemberAccessUseCase>(),
        setRoles: getIt<SetMemberRolesUseCase>(),
      ),
    )
    ..registerFactoryParam<MemberRolesCubit, int, void>(
      (userId, _) => MemberRolesCubit(
        userId: userId,
        getRoles: getIt<GetRolesUseCase>(),
        getAccess: getIt<GetMemberAccessUseCase>(),
        setRoles: getIt<SetMemberRolesUseCase>(),
      ),
    );
}
