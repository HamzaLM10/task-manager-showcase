import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_dimens.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/dashboard_statistics.dart';

class WorkReportsCard extends StatelessWidget {
  const WorkReportsCard({super.key, required this.reports});

  final WorkReportStats reports;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = context.colors;
    final textTheme = Theme.of(context).textTheme;

    return Container(
      padding: const EdgeInsets.all(AppSpacing.card + 2),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(AppRadius.card + 4),
        border: Border.all(color: colors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: colors.warning.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(AppRadius.small + 2),
                ),
                child: Icon(
                  Icons.description_rounded,
                  color: colors.warning,
                  size: 22,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  l10n.workReportsTitle,
                  style: textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _Figure(value: reports.today, label: l10n.reportsToday),
              ),
              _divider(colors),
              Expanded(
                child: _Figure(
                  value: reports.thisWeek,
                  label: l10n.reportsThisWeek,
                ),
              ),
              _divider(colors),
              Expanded(
                child: _Figure(
                  value: reports.thisMonth,
                  label: l10n.reportsThisMonth,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _divider(AppColorTokens colors) {
    return Container(width: 1, height: 36, color: colors.divider);
  }
}

class _Figure extends StatelessWidget {
  const _Figure({required this.value, required this.label});

  final int value;
  final String label;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final textTheme = Theme.of(context).textTheme;
    return Column(
      children: [
        Text(
          '$value',
          style: textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          textAlign: TextAlign.center,
          style: textTheme.labelMedium?.copyWith(color: colors.secondaryText),
        ),
      ],
    );
  }
}
