import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/project_enums.dart';
import 'project_visuals.dart';

/// اختيار الحالة (2×2) والأولوية (صف واحد) كبطاقات ملوّنة تتبدّل بحركة
/// ناعمة، بدل القوائم المنسدلة.
class ProjectStatusPicker extends StatelessWidget {
  const ProjectStatusPicker({
    super.key,
    required this.value,
    required this.onChanged,
  });

  final ProjectStatus value;
  final ValueChanged<ProjectStatus> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = context.colors;
    final statuses = ProjectStatus.values;

    Widget cell(ProjectStatus status) {
      return Expanded(
        child: _ChoiceTile(
          label: status.label(l10n),
          icon: status.icon,
          color: status.color(colors),
          selected: status == value,
          onTap: () => onChanged(status),
        ),
      );
    }

    return Column(
      children: [
        for (var row = 0; row < statuses.length; row += 2) ...[
          if (row > 0) const SizedBox(height: 10),
          Row(
            children: [
              cell(statuses[row]),
              const SizedBox(width: 10),
              if (row + 1 < statuses.length)
                cell(statuses[row + 1])
              else
                const Spacer(),
            ],
          ),
        ],
      ],
    );
  }
}

class ProjectPriorityPicker extends StatelessWidget {
  const ProjectPriorityPicker({
    super.key,
    required this.value,
    required this.onChanged,
  });

  final ProjectPriority value;
  final ValueChanged<ProjectPriority> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = context.colors;

    return Row(
      children: [
        for (final priority in ProjectPriority.values) ...[
          if (priority != ProjectPriority.values.first)
            const SizedBox(width: 8),
          Expanded(
            child: _ChoiceTile(
              label: priority.label(l10n),
              icon: Icons.flag_rounded,
              color: priority.color(colors),
              selected: priority == value,
              compact: true,
              onTap: () => onChanged(priority),
            ),
          ),
        ],
      ],
    );
  }
}

class _ChoiceTile extends StatelessWidget {
  const _ChoiceTile({
    required this.label,
    required this.icon,
    required this.color,
    required this.selected,
    required this.onTap,
    this.compact = false,
  });

  final String label;
  final IconData icon;
  final Color color;
  final bool selected;
  final bool compact;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final textTheme = Theme.of(context).textTheme;
    final radius = BorderRadius.circular(16);

    final content = compact
        ? Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 20, color: color),
              const SizedBox(height: 4),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(label, style: _labelStyle(textTheme, colors)),
              ),
            ],
          )
        : Row(
            children: [
              Icon(icon, size: 20, color: color),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: _labelStyle(textTheme, colors),
                ),
              ),
              AnimatedOpacity(
                duration: const Duration(milliseconds: 160),
                opacity: selected ? 1 : 0,
                child: Icon(Icons.check_circle_rounded, size: 18, color: color),
              ),
            ],
          );

    return Semantics(
      button: true,
      selected: selected,
      label: label,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        curve: Curves.easeOut,
        decoration: BoxDecoration(
          color: selected
              ? color.withValues(alpha: 0.16)
              : colors.inputBackground,
          borderRadius: radius,
          border: Border.all(
            color: selected ? color : colors.border,
            width: selected ? 1.6 : 1,
          ),
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: radius,
            onTap: onTap,
            child: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: compact ? 4 : 12,
                vertical: compact ? 10 : 12,
              ),
              child: content,
            ),
          ),
        ),
      ),
    );
  }

  TextStyle? _labelStyle(TextTheme textTheme, AppColorTokens colors) {
    return textTheme.labelLarge?.copyWith(
      color: colors.primaryText,
      fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
    );
  }
}
