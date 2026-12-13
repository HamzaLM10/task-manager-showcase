import '../../../../core/error/result.dart';
import '../../../members/domain/entities/cached_list.dart';
import '../entities/permission_catalog.dart';
import '../entities/role.dart';

abstract class RolesRepository {
  Future<CachedList<Role>?> getCachedRoles();

  Future<Result<List<Role>>> getRoles();

  Future<PermissionCatalog?> getCachedCatalog();

  Future<Result<PermissionCatalog>> getCatalog();

  /// [roleId] null = إنشاء، وإلا تعديل.
  Future<Result<Role>> saveRole(RoleDraft draft, {int? roleId});

  Future<Result<void>> deleteRole(int roleId);

  Future<Result<MemberAccess>> getMemberAccess(int userId);

  /// يستبدل أدوار العضو بالقائمة المعطاة تماماً.
  Future<Result<MemberAccess>> setMemberRoles(int userId, List<int> roleIds);

  /// أدوار كل عضو من [userIds] (لا يوجد endpoint يعيد أعضاء دور). من تعذّر
  /// جلبه يغيب من الخريطة.
  Future<Result<Map<int, List<RoleRef>>>> getAssignments(List<int> userIds);
}
