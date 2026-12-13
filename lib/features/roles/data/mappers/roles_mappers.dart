import '../../domain/entities/permission_catalog.dart';
import '../../domain/entities/role.dart';

List<String> _strings(Object? raw) {
  if (raw is! List) {
    return const [];
  }
  return [
    for (final item in raw)
      if (item is String) item,
  ];
}

Role parseRole(Map<String, dynamic> json) {
  final description = json['description'];
  return Role(
    id: json['id'] as int? ?? 0,
    name: json['name'] as String? ?? '',
    description: description is String && description.trim().isNotEmpty
        ? description
        : null,
    parentId: json['parent_id'] as int?,
    permissions: _strings(json['permissions']),
    usersCount: json['users_count'] as int? ?? 0,
  );
}

PermissionCatalog parseCatalog(List<dynamic> data) {
  final groups = <PermissionGroup>[];
  for (final raw in data) {
    if (raw is! Map<String, dynamic>) {
      continue;
    }
    final items = <PermissionItem>[];
    final rawItems = raw['permissions'];
    if (rawItems is List) {
      for (final item in rawItems) {
        if (item is! Map<String, dynamic>) {
          continue;
        }
        final code = item['code'];
        if (code is! String) {
          continue;
        }
        items.add(
          PermissionItem(
            code: code,
            label: item['label'] as String? ?? code,
            dependsOn: _strings(item['depends_on']),
          ),
        );
      }
    }
    groups.add(
      PermissionGroup(
        feature: raw['feature'] as String?,
        label: raw['label'] as String? ?? '',
        permissions: items,
      ),
    );
  }
  return PermissionCatalog(groups);
}

MemberAccess parseMemberAccess(Map<String, dynamic> json) {
  final roles = <RoleRef>[];
  final raw = json['roles'];
  if (raw is List) {
    for (final item in raw) {
      if (item is Map<String, dynamic> && item['id'] is int) {
        roles.add(
          RoleRef(id: item['id'] as int, name: item['name'] as String? ?? ''),
        );
      }
    }
  }
  return MemberAccess(
    userId: json['user_id'] as int? ?? 0,
    isOwner: json['is_owner'] as bool? ?? false,
    roles: roles,
  );
}
