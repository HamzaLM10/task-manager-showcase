import '../../../../core/error/result.dart';
import '../../../members/domain/entities/cached_list.dart';
import '../entities/permission_catalog.dart';
import '../entities/role.dart';
import '../repositories/roles_repository.dart';

class GetCachedRolesUseCase {
  const GetCachedRolesUseCase(this._repository);

  final RolesRepository _repository;

  Future<CachedList<Role>?> call() => _repository.getCachedRoles();
}

class GetRolesUseCase {
  const GetRolesUseCase(this._repository);

  final RolesRepository _repository;

  Future<Result<List<Role>>> call() => _repository.getRoles();
}

class GetCachedPermissionCatalogUseCase {
  const GetCachedPermissionCatalogUseCase(this._repository);

  final RolesRepository _repository;

  Future<PermissionCatalog?> call() => _repository.getCachedCatalog();
}

class GetPermissionCatalogUseCase {
  const GetPermissionCatalogUseCase(this._repository);

  final RolesRepository _repository;

  Future<Result<PermissionCatalog>> call() => _repository.getCatalog();
}

class SaveRoleUseCase {
  const SaveRoleUseCase(this._repository);

  final RolesRepository _repository;

  Future<Result<Role>> call(RoleDraft draft, {int? roleId}) {
    return _repository.saveRole(draft, roleId: roleId);
  }
}

class DeleteRoleUseCase {
  const DeleteRoleUseCase(this._repository);

  final RolesRepository _repository;

  Future<Result<void>> call(int roleId) => _repository.deleteRole(roleId);
}

class GetMemberAccessUseCase {
  const GetMemberAccessUseCase(this._repository);

  final RolesRepository _repository;

  Future<Result<MemberAccess>> call(int userId) {
    return _repository.getMemberAccess(userId);
  }
}

class SetMemberRolesUseCase {
  const SetMemberRolesUseCase(this._repository);

  final RolesRepository _repository;

  Future<Result<MemberAccess>> call(int userId, List<int> roleIds) {
    return _repository.setMemberRoles(userId, roleIds);
  }
}

class GetRoleAssignmentsUseCase {
  const GetRoleAssignmentsUseCase(this._repository);

  final RolesRepository _repository;

  Future<Result<Map<int, List<RoleRef>>>> call(List<int> userIds) {
    return _repository.getAssignments(userIds);
  }
}
