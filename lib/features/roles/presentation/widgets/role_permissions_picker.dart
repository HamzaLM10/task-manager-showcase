import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_dimens.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/permission_catalog.dart';
import 'role_visuals.dart';

/// اختيار صلاحيات الدور: بحث، شرائح ميزات، ومجموعات قابلة للطي بمفتاح لكل
/// صلاحية ولكل مجموعة. صفوف المجموعة تُبنى عند فتحها فقط.
/// التبعيات تُطبَّق تلقائياً: تفعيل صلاحية يفعّل ما تعتمد عليه، وإلغاء
/// أساسية يلغي التابعة لها (فلا نصل لـ 422 من السيرفر).
class RolePermissionsPicker extends StatefulWidget {
  const RolePermissionsPicker({
    super.key,
    required this.catalog,
    required this.selected,
    required this.onChanged,
    required this.onNotice,
  });

  final PermissionCatalog catalog;
  final Set<String> selected;
  final ValueChanged<Set<String>> onChanged;

  /// رسالة قصيرة عند إضافة/إزالة صلاحيات تلقائياً بسبب التبعيات.
  final ValueChanged<String> onNotice;

  @override
  State<RolePermissionsPicker> createState() => _RolePermissionsPickerState();
}

class _RolePermissionsPickerState extends State<RolePermissionsPicker> {
  final TextEditingController _search = TextEditingController();

  /// null = كل الميزات، وإلا فهرس المجموعة في الكتالوج.
  int? _groupIndex;
  final Set<int> _expanded = {};

  @override
  void initState() {
    super.initState();
    _search.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  void _setOne(PermissionItem item, bool on) {
    final l10n = AppLocalizations.of(context)!;
    final catalog = widget.catalog;
    final next = {...widget.selected};
    if (on) {
      final needed = catalog.withDependencies(item.code);
      final added = needed.where((c) => !next.contains(c)).length - 1;
      next.addAll(needed);
      if (added > 0) {
        widget.onNotice(l10n.roleDependenciesAdded(added));
      }
    } else {
      final removing = {item.code, ...catalog.dependentsOf(item.code)};
      final removed = removing.where(next.contains).length - 1;
      next.removeAll(removing);
      if (removed > 0) {
        widget.onNotice(l10n.roleDependentsRemoved(removed));
      }
    }
    widget.onChanged(next);
  }

  void _setGroup(PermissionGroup group, bool on) {
    final catalog = widget.catalog;
    final next = {...widget.selected};
    for (final item in group.permissions) {
      if (on) {
        next.addAll(catalog.withDependencies(item.code));
      } else {
        next
          ..remove(item.code)
          ..removeAll(catalog.dependentsOf(item.code));
      }
    }
    widget.onChanged(next);
  }

  int _selectedIn(PermissionGroup group) {
    return group.permissions
        .where((item) => widget.selected.contains(item.code))
        .length;
  }

  void _toggleExpanded(int index) {
    setState(() {
      if (!_expanded.remove(index)) {
        _expanded.add(index);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = context.colors;
    final textTheme = Theme.of(context).textTheme;
    final catalog = widget.catalog;
    final needle = _search.text.trim().toLowerCase();
    final total = catalog.total;
    final selectedCount =
        catalog.groups.fold<int>(0, (sum, g) => sum + _selectedIn(g));
    final forceOpen = needle.isNotEmpty || _groupIndex != null;

    final shown = <({
      int index,
      PermissionGroup group,
      List<PermissionItem> items,
    })>[];
    for (var i = 0; i < catalog.groups.length; i++) {
      if (_groupIndex != null && _groupIndex != i) {
        continue;
      }
      final group = catalog.groups[i];
      final items = [
        for (final item in group.permissions)
          if (needle.isEmpty ||
              permissionLabel(l10n, item).toLowerCase().contains(needle) ||
              item.code.toLowerCase().contains(needle))
            item,
      ];
      if (items.isNotEmpty) {
        shown.add((index: i, group: group, items: items));
      }
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: colors.accent.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                l10n.rolePermissionsSelected(selectedCount, total),
                style: textTheme.labelLarge?.copyWith(
                  fontWeight: FontWeight.w800,
                  color: colors.primaryText,
                ),
              ),
            ),
            const Spacer(),
            TextButton(
              onPressed: selectedCount == 0
                  ? null
                  : () => widget.onChanged(<String>{}),
              child: Text(l10n.roleClearAll),
            ),
            TextButton(
              onPressed: selectedCount == total
                  ? null
                  : () => widget.onChanged({
                        ...widget.selected,
                        for (final g in catalog.groups)
                          for (final i in g.permissions) i.code,
                      }),
              child: Text(l10n.roleSelectAll),
            ),
          ],
        ),
        const SizedBox(height: 8),
        ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: LinearProgressIndicator(
            minHeight: 5,
            value: total == 0 ? 0.0 : selectedCount / total,
            backgroundColor: colors.surfaceElevated.withValues(alpha: 0.6),
            color: colors.accent,
          ),
        ),
        const SizedBox(height: 14),
        TextField(
          controller: _search,
          decoration: InputDecoration(
            hintText: l10n.rolePermissionsSearchHint,
            prefixIcon: const Icon(Icons.search_rounded),
            suffixIcon: _search.text.isEmpty
                ? null
                : IconButton(
                    icon: const Icon(Icons.close_rounded),
                    onPressed: _search.clear,
                  ),
          ),
        ),
        const SizedBox(height: 12),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              _FilterChip(
                icon: Icons.apps_rounded,
                label: '${l10n.roleAllFeatures} ($total)',
                selected: _groupIndex == null,
                onTap: () => setState(() => _groupIndex = null),
              ),
              for (var i = 0; i < catalog.groups.length; i++) ...[
                const SizedBox(width: 8),
                _FilterChip(
                  icon: featureIcon(catalog.groups[i].feature),
                  label: '${groupLabel(l10n, catalog.groups[i])} '
                      '(${_selectedIn(catalog.groups[i])}/'
                      '${catalog.groups[i].permissions.length})',
                  selected: _groupIndex == i,
                  onTap: () => setState(() => _groupIndex = i),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 14),
        for (final entry in shown) ...[
          _GroupCard(
            group: entry.group,
            items: entry.items,
            selected: widget.selected,
            selectedCount: _selectedIn(entry.group),
            catalog: catalog,
            expanded: forceOpen || _expanded.contains(entry.index),
            onToggleExpanded: () => _toggleExpanded(entry.index),
            onToggleItem: _setOne,
            onToggleGroup: (on) => _setGroup(entry.group, on),
          ),
          const SizedBox(height: 12),
        ],
      ],
    );
  }
}

class _FilterChip extends StatelessWidget {
  const _FilterChip({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Material(
      color: selected ? colors.primary : colors.surfaceElevated.withValues(alpha: 0.5),
      shape: const StadiumBorder(),
      child: InkWell(
        customBorder: const StadiumBorder(),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                icon,
                size: 16,
                color: selected ? colors.onPrimary : colors.primary,
              ),
              const SizedBox(width: 6),
              Text(
                label,
                style: Theme.of(context).textTheme.labelMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: selected ? colors.onPrimary : colors.primaryText,
                    ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _GroupCard extends StatelessWidget {
  const _GroupCard({
    required this.group,
    required this.items,
    required this.selected,
    required this.selectedCount,
    required this.catalog,
    required this.expanded,
    required this.onToggleExpanded,
    required this.onToggleItem,
    required this.onToggleGroup,
  });

  final PermissionGroup group;
  final List<PermissionItem> items;
  final Set<String> selected;
  final int selectedCount;
  final PermissionCatalog catalog;
  final bool expanded;
  final VoidCallback onToggleExpanded;
  final void Function(PermissionItem item, bool on) onToggleItem;
  final ValueChanged<bool> onToggleGroup;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = context.colors;
    final textTheme = Theme.of(context).textTheme;
    final allOn = selectedCount == group.permissions.length;

    return Material(
      color: colors.background,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.card),
        side: BorderSide(color: colors.border),
      ),
      child: Column(
        children: [
          InkWell(
            onTap: onToggleExpanded,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(14, 8, 8, 8),
              child: Row(
                children: [
                  Icon(featureIcon(group.feature), color: colors.primary),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      groupLabel(l10n, group),
                      style: textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w800,
                        color: colors.primaryText,
                      ),
                    ),
                  ),
                  Text(
                    '$selectedCount/${group.permissions.length}',
                    style: textTheme.labelMedium?.copyWith(
                      color: colors.secondaryText,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Switch(value: allOn, onChanged: onToggleGroup),
                  Icon(
                    expanded
                        ? Icons.expand_less_rounded
                        : Icons.expand_more_rounded,
                    color: colors.secondaryText,
                  ),
                ],
              ),
            ),
          ),
          if (expanded) ...[
            Divider(height: 1, color: colors.divider),
            for (final item in items)
              _PermissionRow(
                item: item,
                value: selected.contains(item.code),
                catalog: catalog,
                onChanged: (on) => onToggleItem(item, on),
              ),
          ],
        ],
      ),
    );
  }
}

class _PermissionRow extends StatelessWidget {
  const _PermissionRow({
    required this.item,
    required this.value,
    required this.catalog,
    required this.onChanged,
  });

  final PermissionItem item;
  final bool value;
  final PermissionCatalog catalog;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = context.colors;
    final textTheme = Theme.of(context).textTheme;

    final requires = [
      for (final code in item.dependsOn)
        catalog.find(code) == null
            ? code
            : permissionLabel(l10n, catalog.find(code)!),
    ].join('، ');

    return InkWell(
      onTap: () => onChanged(!value),
      child: Padding(
        padding: const EdgeInsetsDirectional.fromSTEB(14, 8, 8, 8),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    permissionLabel(l10n, item),
                    style: textTheme.bodyMedium?.copyWith(
                      color: colors.primaryText,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  if (requires.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Icon(Icons.link_rounded,
                            size: 14, color: colors.warning),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            l10n.roleRequires(requires),
                            style: textTheme.labelSmall?.copyWith(
                              color: colors.warning,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(width: 8),
            Switch(value: value, onChanged: onChanged),
          ],
        ),
      ),
    );
  }
}
