import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/error/result.dart';
import '../../domain/entities/permission_catalog.dart';
import '../../domain/entities/role.dart';
import '../../domain/usecases/roles_use_cases.dart';

class RoleFormState extends Equatable {
  const RoleFormState({
    this.loading = true,
    this.failure,
    this.catalog,
    this.roles = const [],
    this.isSubmitting = false,
  });

  final bool loading;
  final Failure? failure;
  final PermissionCatalog? catalog;
  final List<Role> roles;
  final bool isSubmitting;

  RoleFormState copyWith({
    bool? loading,
    Failure? failure,
    bool clearFailure = false,
    PermissionCatalog? catalog,
    List<Role>? roles,
    bool? isSubmitting,
  }) {
    return RoleFormState(
      loading: loading ?? this.loading,
      failure: clearFailure ? null : failure ?? this.failure,
      catalog: catalog ?? this.catalog,
      roles: roles ?? this.roles,
      isSubmitting: isSubmitting ?? this.isSubmitting,
    );
  }

  @override
  List<Object?> get props => [loading, failure, catalog, roles, isSubmitting];
}

/// نموذج الدور: يجلب الكتالوج وقائمة الأدوار (لاختيار الدور الأب) ثم يحفظ.
class RoleFormCubit extends Cubit<RoleFormState> {
  RoleFormCubit({
    required GetCachedPermissionCatalogUseCase getCachedCatalog,
    required GetPermissionCatalogUseCase getCatalog,
    required GetCachedRolesUseCase getCachedRoles,
    required GetRolesUseCase getRoles,
    required SaveRoleUseCase saveRole,
  })  : _getCachedCatalog = getCachedCatalog,
        _getCatalog = getCatalog,
        _getCachedRoles = getCachedRoles,
        _getRoles = getRoles,
        _saveRole = saveRole,
        super(const RoleFormState());

  final GetCachedPermissionCatalogUseCase _getCachedCatalog;
  final GetPermissionCatalogUseCase _getCatalog;
  final GetCachedRolesUseCase _getCachedRoles;
  final GetRolesUseCase _getRoles;
  final SaveRoleUseCase _saveRole;

  Future<void> load() async {
    final cachedCatalog = await _getCachedCatalog();
    final cachedRoles = await _getCachedRoles();
    if (isClosed) {
      return;
    }
    if (cachedCatalog != null && cachedRoles != null) {
      emit(
        RoleFormState(
          loading: false,
          catalog: cachedCatalog,
          roles: cachedRoles.items,
        ),
      );
    } else {
      emit(const RoleFormState());
    }

    final catalogResult = await _getCatalog();
    final rolesResult = await _getRoles();
    if (isClosed) {
      return;
    }
    final catalog = catalogResult.fold<PermissionCatalog?>((_) => null, (d) => d);
    final roles = rolesResult.fold<List<Role>?>((_) => null, (d) => d);
    if (catalog != null && roles != null) {
      emit(RoleFormState(loading: false, catalog: catalog, roles: roles));
      return;
    }
    // فشل التحديث: نُبقي ما عندنا من الكاش إن وُجد.
    if (state.catalog == null) {
      final failure = catalogResult.fold<Failure?>((f) => f, (_) => null) ??
          rolesResult.fold<Failure?>((f) => f, (_) => null) ??
          const UnknownFailure();
      emit(RoleFormState(loading: false, failure: failure));
    }
  }

  Future<Result<Role>> submit(RoleDraft draft, {int? roleId}) async {
    emit(state.copyWith(isSubmitting: true));
    final result = await _saveRole(draft, roleId: roleId);
    if (!isClosed) {
      emit(state.copyWith(isSubmitting: false));
    }
    return result;
  }
}
