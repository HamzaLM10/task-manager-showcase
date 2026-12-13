import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_dimens.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/position.dart';

class PositionTile extends StatelessWidget {
  const PositionTile({
    super.key,
    required this.position,
    required this.canManage,
    required this.onEdit,
    required this.onToggleActive,
  });

  final Position position;
  final bool canManage;
  final VoidCallback onEdit;
  final ValueChanged<bool> onToggleActive;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = context.colors;
    final textTheme = Theme.of(context).textTheme;
    final active = position.isActive;

    return Opacity(
      opacity: active ? 1 : 0.75,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: colors.surface,
          borderRadius: BorderRadius.circular(AppRadius.card),
          border: Border.all(color: colors.border),
        ),
        child: Row(
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: colors.accent.withValues(alpha: 0.16),
                shape: BoxShape.circle,
              ),
              child: Icon(Icons.work_rounded, color: colors.accent, size: 22),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    position.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                      color: colors.primaryText,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    active ? l10n.statusActive : l10n.statusInactive,
                    style: textTheme.labelMedium?.copyWith(
                      color: active ? colors.success : colors.secondaryText,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
            if (canManage) ...[
              IconButton(
                onPressed: onEdit,
                tooltip: l10n.editPositionTitle,
                icon: Icon(Icons.edit_outlined, color: colors.secondaryText),
              ),
              Switch(value: active, onChanged: onToggleActive),
            ],
          ],
        ),
      ),
    );
  }
}
