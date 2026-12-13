import '../../../../core/error/exceptions.dart';
import '../../../../core/error/result.dart';
import '../../../../core/events/data_change_bus.dart';
import '../../../members/domain/entities/cached_list.dart';
import '../../domain/entities/permission_catalog.dart';
import '../../domain/entities/role.dart';
import '../../domain/repositories/roles_repository.dart';
import '../datasources/roles_local_data_source.dart';
import '../datasources/roles_remote_data_source.dart';
import '../mappers/roles_mappers.dart';

class RolesRepositoryImpl implements RolesRepository {
  const RolesRepositoryImpl({
    required RolesRemoteDataSource remote,
    required RolesLocalDataSource local,
    required DataChangeBus changes,
  })  : _remote = remote,
        _local = local,
        _changes = changes;

  final RolesRemoteDataSource _remote;
  final RolesLocalDataSource _local;
  final DataChangeBus _changes;

  static const int _concurrency = 5;

  @override
  Future<CachedList<Role>?> getCachedRoles() async {
    try {
      final cached = await _local.read(RolesLocalDataSource.rolesKey);
      final data = cached?.data;
      if (cached == null || data is! List) {
        return null;
      }
      return CachedList(
        [
          for (final item in data)
            if (item is Map<String, dynamic>) parseRole(item),
        ],
        cached.cachedAt,
      );
    } catch (_) {
      return null;
    }
  }

  @override
  Future<Result<List<Role>>> getRoles() {
    return guardResult(() async {
      final rows = await _remote.fetchRoles();
      try {
        await _local.save(RolesLocalDataSource.rolesKey, rows);
      } catch (_) {
        // الكاش تحسين فقط.
      }
      return [for (final json in rows) parseRole(json)];
    });
  }

  @override
  Future<PermissionCatalog?> getCachedCatalog() async {
    try {
      final cached = await _local.read(RolesLocalDataSource.catalogKey);
      final data = cached?.data;
      if (data is! List) {
        return null;
      }
      return parseCatalog(data);
    } catch (_) {
      return null;
    }
  }

  @override
  Future<Result<PermissionCatalog>> getCatalog() {
    return guardResult(() async {
      final raw = await _remote.fetchCatalog();
      try {
        await _local.save(RolesLocalDataSource.catalogKey, raw);
      } catch (_) {
        // الكاش تحسين فقط.
      }
      return parseCatalog(raw);
    });
  }

  @override
  Future<Result<Role>> saveRole(RoleDraft draft, {int? roleId}) async {
    final result = await guardResult(() async {
      final description = draft.description.trim();
      final body = <String, dynamic>{
        'name': draft.name.trim(),
        'description': description.isEmpty ? null : description,
        'parent_id': draft.parentId,
        'permissions': draft.permissions,
      };
      final json = roleId == null
          ? await _remote.createRole(body)
          : await _remote.updateRole(roleId, body);
      return parseRole(json);
    });
    return _announce(result);
  }

  @override
  Future<Result<void>> deleteRole(int roleId) async {
    final result = await guardResult(() => _remote.deleteRole(roleId));
    return _announce(result);
  }

  @override
  Future<Result<MemberAccess>> getMemberAccess(int userId) {
    return guardResult(() async {
      return parseMemberAccess(await _remote.fetchAccess(userId));
    });
  }

  @override
  Future<Result<MemberAccess>> setMemberRoles(int userId, List<int> roleIds) async {
    final result = await guardResult(() async {
      return parseMemberAccess(
        await _remote.updateUserRoles(userId, roleIds),
      );
    });
    return _announce(result);
  }

  @override
  Future<Result<Map<int, List<RoleRef>>>> getAssignments(List<int> userIds) {
    return guardResult(() async {
      final out = <int, List<RoleRef>>{};
      AppException? firstError;
      var next = 0;

      Future<void> worker() async {
        while (next < userIds.length) {
          final id = userIds[next++];
          try {
            out[id] = parseMemberAccess(await _remote.fetchAccess(id)).roles;
          } on AppException catch (e) {
            // مدير آخر أو عضو لا نملك إدارته قد يرفضه السيرفر: نتجاوزه.
            firstError ??= e;
          }
        }
      }

      await Future.wait([for (var i = 0; i < _concurrency; i++) worker()]);
      final error = firstError;
      if (out.isEmpty && userIds.isNotEmpty && error != null) {
        throw error;
      }
      return out;
    });
  }

  Result<T> _announce<T>(Result<T> result) {
    if (result is Success<T>) {
      _changes.notify(DataChange.roles);
    }
    return result;
  }
}
