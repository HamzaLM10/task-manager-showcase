import 'package:equatable/equatable.dart';

class PermissionItem extends Equatable {
  const PermissionItem({
    required this.code,
    required this.label,
    this.dependsOn = const [],
  });

  final String code;

  /// نص السيرفر (عربي فقط). الواجهة تترجم الأكواد المعروفة محلياً.
  final String label;
  final List<String> dependsOn;

  @override
  List<Object?> get props => [code, label, dependsOn];
}

class PermissionGroup extends Equatable {
  const PermissionGroup({
    required this.feature,
    required this.label,
    required this.permissions,
  });

  /// null للصلاحيات الأساسية (الإدارة العامة).
  final String? feature;
  final String label;
  final List<PermissionItem> permissions;

  @override
  List<Object?> get props => [feature, label, permissions];
}

/// كتالوج الصلاحيات المتاحة للشركة مجمّعة حسب الميزة، مع التبعيات.
class PermissionCatalog extends Equatable {
  const PermissionCatalog(this.groups);

  final List<PermissionGroup> groups;

  int get total => [for (final g in groups) g.permissions.length]
      .fold<int>(0, (sum, n) => sum + n);

  PermissionItem? find(String code) {
    for (final group in groups) {
      for (final item in group.permissions) {
        if (item.code == code) {
          return item;
        }
      }
    }
    return null;
  }

  bool contains(String code) => find(code) != null;

  /// الصلاحية مع كل ما تعتمد عليه (تعدّياً).
  Set<String> withDependencies(String code) {
    final result = <String>{};
    void visit(String current) {
      if (!result.add(current)) {
        return;
      }
      for (final dep in find(current)?.dependsOn ?? const <String>[]) {
        visit(dep);
      }
    }

    visit(code);
    return result;
  }

  /// كل الصلاحيات التي تعتمد على [code] (تعدّياً)، دون [code] نفسها.
  Set<String> dependentsOf(String code) {
    final result = <String>{};
    var changed = true;
    final blocked = <String>{code};
    while (changed) {
      changed = false;
      for (final group in groups) {
        for (final item in group.permissions) {
          if (blocked.contains(item.code)) {
            continue;
          }
          if (item.dependsOn.any(blocked.contains)) {
            blocked.add(item.code);
            result.add(item.code);
            changed = true;
          }
        }
      }
    }
    return result;
  }

  @override
  List<Object?> get props => [groups];
}
