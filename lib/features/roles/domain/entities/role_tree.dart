import 'role.dart';

/// صف جاهز للرسم في شجرة الأدوار.
class RoleTreeRow {
  const RoleTreeRow({
    required this.role,
    required this.depth,
    required this.guides,
    required this.isLast,
    required this.childCount,
    required this.collapsed,
  });

  final Role role;

  /// 0 للأدوار المباشرة تحت الشركة.
  final int depth;

  /// لكل مستوى سابق: هل لسلف ذلك المستوى إخوة لاحقون (خط عمودي مستمر).
  final List<bool> guides;
  final bool isLast;
  final int childCount;
  final bool collapsed;
}

Map<int?, List<Role>> _childrenByParent(List<Role> roles) {
  final ids = {for (final r in roles) r.id};
  final map = <int?, List<Role>>{};
  for (final role in roles) {
    // دور أبوه غير موجود في القائمة يُعامل كجذر.
    final parent = role.parentId != null && ids.contains(role.parentId)
        ? role.parentId
        : null;
    map.putIfAbsent(parent, () => []).add(role);
  }
  return map;
}

/// يبني صفوف الشجرة. مع [query] غير فارغ تظهر الأدوار المطابقة مع أسلافها
/// وتُفتح كل الفروع.
List<RoleTreeRow> buildRoleRows(
  List<Role> roles, {
  Set<int> collapsed = const {},
  String query = '',
}) {
  final children = _childrenByParent(roles);
  final byId = {for (final r in roles) r.id: r};
  final needle = query.trim().toLowerCase();
  final searching = needle.isNotEmpty;

  Set<int>? visible;
  if (searching) {
    visible = <int>{};
    for (final role in roles) {
      if (role.name.toLowerCase().contains(needle)) {
        var current = role;
        visible.add(current.id);
        while (current.parentId != null && byId[current.parentId] != null) {
          current = byId[current.parentId]!;
          if (!visible.add(current.id)) {
            break;
          }
        }
      }
    }
  }

  List<Role> visibleChildren(int? parentId) {
    final list = children[parentId] ?? const <Role>[];
    if (visible == null) {
      return list;
    }
    return [
      for (final r in list)
        if (visible.contains(r.id)) r,
    ];
  }

  final rows = <RoleTreeRow>[];
  final seen = <int>{};

  void visit(Role role, int depth, List<bool> guides, bool isLast) {
    if (!seen.add(role.id)) {
      return;
    }
    final kids = visibleChildren(role.id);
    final isCollapsed = !searching && collapsed.contains(role.id);
    rows.add(
      RoleTreeRow(
        role: role,
        depth: depth,
        guides: guides,
        isLast: isLast,
        childCount: kids.length,
        collapsed: isCollapsed,
      ),
    );
    if (isCollapsed) {
      return;
    }
    for (var i = 0; i < kids.length; i++) {
      visit(kids[i], depth + 1, [...guides, !isLast], i == kids.length - 1);
    }
  }

  final roots = visibleChildren(null);
  for (var i = 0; i < roots.length; i++) {
    visit(roots[i], 0, const [], i == roots.length - 1);
  }
  return rows;
}

/// كل أبناء [id] وأحفاده.
Set<int> descendantIds(List<Role> roles, int id) {
  final children = _childrenByParent(roles);
  final result = <int>{};
  void visit(int current) {
    for (final child in children[current] ?? const <Role>[]) {
      if (result.add(child.id)) {
        visit(child.id);
      }
    }
  }

  visit(id);
  return result;
}

/// المسار من أعلى سلف إلى [role] (يشمل [role]).
List<Role> rolePath(List<Role> roles, Role role) {
  final byId = {for (final r in roles) r.id: r};
  final path = <Role>[role];
  var current = role;
  while (current.parentId != null && byId[current.parentId] != null) {
    current = byId[current.parentId]!;
    if (path.contains(current)) {
      break;
    }
    path.insert(0, current);
  }
  return path;
}

List<Role> directChildren(List<Role> roles, int id) {
  return [
    for (final r in roles)
      if (r.parentId == id) r,
  ];
}
