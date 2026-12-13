import 'package:flutter/material.dart';
import 'package:intl/intl.dart' hide TextDirection;

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_dimens.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/project_enums.dart';
import '../../domain/entities/project_filter.dart';
import 'project_visuals.dart';

/// ورقة تصفية المشاريع (الأولوية + نطاق التاريخ). الحالة لها شرائح في الصفحة.
/// تُرجع الفلتر الجديد، أو null إذا أُغلقت بلا تطبيق.
///
/// [title] اختياري (الافتراضي عنوان المشاريع)، لتستعمل المهام الورقة نفسها.
Future<ProjectFilter?> showProjectFilterSheet(
  BuildContext context, {
  required ProjectFilter current,
  String? title,
}) {
  return showModalBottomSheet<ProjectFilter>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    backgroundColor: context.colors.background,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.sheet)),
    ),
    builder: (_) => _FilterBody(current: current, title: title),
  );
}

class _FilterBody extends StatefulWidget {
  const _FilterBody({required this.current, this.title});

  final ProjectFilter current;
  final String? title;

  @override
  State<_FilterBody> createState() => _FilterBodyState();
}

class _FilterBodyState extends State<_FilterBody> {
  late ProjectPriority? _priority = widget.current.priority;
  late DateTime? _from = widget.current.startFrom;
  late DateTime? _to = widget.current.endTo;

  Future<void> _pickDate({required bool isFrom}) async {
    final initial = (isFrom ? _from : _to) ?? DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked == null || !mounted) {
      return;
    }
    setState(() {
      if (isFrom) {
        _from = picked;
      } else {
        _to = picked;
      }
    });
  }

  ProjectFilter _result() {
    var from = _from;
    var to = _to;
    // لو اختار المستخدم "من" بعد "إلى" نبدّلهما بدل أن نُرجع نتيجة فارغة.
    if (from != null && to != null && from.isAfter(to)) {
      final swap = from;
      from = to;
      to = swap;
    }
    return widget.current.withAdvanced(
      priority: _priority,
      startFrom: from,
      endTo: to,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = context.colors;
    final insets = MediaQuery.of(context).viewInsets.bottom;
    final textTheme = Theme.of(context).textTheme;
    final labelStyle = textTheme.labelLarge?.copyWith(
      color: colors.secondaryText,
      fontWeight: FontWeight.w700,
    );

    return SafeArea(
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(
          AppSpacing.screen,
          4,
          AppSpacing.screen,
          AppSpacing.screen + insets,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: Text(
                widget.title ?? l10n.filterProjectsTitle,
                style: textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w800,
                  color: colors.primaryText,
                ),
              ),
            ),
            Text(l10n.filterPriority, style: labelStyle),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                _OptionChip(
                  label: l10n.filterAll,
                  selected: _priority == null,
                  onTap: () => setState(() => _priority = null),
                ),
                for (final priority in ProjectPriority.values)
                  _OptionChip(
                    label: priority.label(l10n),
                    selected: _priority == priority,
                    onTap: () => setState(() => _priority = priority),
                  ),
              ],
            ),
            const SizedBox(height: 20),
            Text(l10n.filterDateRange, style: labelStyle),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: _DateField(
                    label: l10n.filterFrom,
                    value: _from,
                    onTap: () => _pickDate(isFrom: true),
                    onClear: () => setState(() => _from = null),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _DateField(
                    label: l10n.filterTo,
                    value: _to,
                    onTap: () => _pickDate(isFrom: false),
                    onClear: () => setState(() => _to = null),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.of(context).pop(
                      widget.current.withAdvanced(),
                    ),
                    child: Text(l10n.resetFilters),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: FilledButton(
                    onPressed: () => Navigator.of(context).pop(_result()),
                    child: Text(l10n.applyFilters),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _OptionChip extends StatelessWidget {
  const _OptionChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
          decoration: BoxDecoration(
            color: selected ? colors.primary : colors.surface,
            borderRadius: BorderRadius.circular(22),
            border: Border.all(
              color: selected ? colors.accent : colors.border,
              width: selected ? 1.4 : 1,
            ),
          ),
          child: Text(
            label,
            style: Theme.of(context).textTheme.labelLarge?.copyWith(
                  color: selected ? colors.onPrimary : colors.primaryText,
                  fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
                ),
          ),
        ),
      ),
    );
  }
}

class _DateField extends StatelessWidget {
  const _DateField({
    required this.label,
    required this.value,
    required this.onTap,
    required this.onClear,
  });

  final String label;
  final DateTime? value;
  final VoidCallback onTap;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = context.colors;
    final textTheme = Theme.of(context).textTheme;
    final locale = Localizations.localeOf(context).toString();
    final radius = BorderRadius.circular(AppRadius.input);
    final selected = value;

    return Material(
      color: colors.inputBackground,
      shape: RoundedRectangleBorder(
        borderRadius: radius,
        side: BorderSide(
          color: selected == null ? colors.inputBorder : colors.accent,
        ),
      ),
      child: InkWell(
        customBorder: RoundedRectangleBorder(borderRadius: radius),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(12, 8, 4, 8),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      label,
                      style: textTheme.labelSmall?.copyWith(
                        color: colors.secondaryText,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      selected == null
                          ? l10n.selectDate
                          : DateFormat.yMMMd(locale).format(selected),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: textTheme.bodyMedium?.copyWith(
                        color: selected == null
                            ? colors.placeholder
                            : colors.primaryText,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
              if (selected != null)
                IconButton(
                  visualDensity: VisualDensity.compact,
                  tooltip: l10n.resetFilters,
                  onPressed: onClear,
                  icon: Icon(
                    Icons.close_rounded,
                    size: 18,
                    color: colors.secondaryText,
                  ),
                )
              else
                Padding(
                  padding: const EdgeInsetsDirectional.only(end: 8),
                  child: Icon(
                    Icons.calendar_today_rounded,
                    size: 18,
                    color: colors.secondaryText,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
