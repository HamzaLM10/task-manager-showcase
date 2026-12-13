import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_dimens.dart';
import '../../../../core/widgets/action_buttons.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/archive_document.dart';
import '../../domain/entities/archive_filter.dart';
import 'archive_pill.dart';
import 'archive_visuals.dart';

/// ورقة "تصفية وترتيب": الحالة وفترتا الإصدار والانتهاء والترتيب. تعيد
/// الفلتر الجديد (الشريحة المحدّدة للتصنيف تبقى كما هي).
Future<ArchiveFilter?> showArchiveFilterSheet(
  BuildContext context, {
  required ArchiveFilter current,
}) {
  return showModalBottomSheet<ArchiveFilter>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    builder: (_) => _FilterSheet(current: current),
  );
}

class _FilterSheet extends StatefulWidget {
  const _FilterSheet({required this.current});

  final ArchiveFilter current;

  @override
  State<_FilterSheet> createState() => _FilterSheetState();
}

class _FilterSheetState extends State<_FilterSheet> {
  late ArchiveStatus? _status = widget.current.status;
  late ArchiveDateRange? _issued = widget.current.issuedRange;
  late ArchiveDateRange? _expiry = widget.current.expiryRange;
  late ArchiveSort _sort = widget.current.sort;
  late bool _descending = widget.current.descending;

  Future<ArchiveDateRange?> _pickRange(ArchiveDateRange? current) async {
    final now = DateTime.now();
    final picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(now.year - 15),
      lastDate: DateTime(now.year + 30),
      initialDateRange: current == null
          ? null
          : DateTimeRange(start: current.start, end: current.end),
    );
    if (picked == null) {
      return current;
    }
    return ArchiveDateRange(picked.start, picked.end);
  }

  Future<void> _pickIssued() async {
    final range = await _pickRange(_issued);
    if (mounted) {
      setState(() => _issued = range);
    }
  }

  Future<void> _pickExpiry() async {
    final range = await _pickRange(_expiry);
    if (mounted) {
      setState(() => _expiry = range);
    }
  }

  String _sortLabel(AppLocalizations l10n, ArchiveSort sort) {
    return switch (sort) {
      ArchiveSort.createdAt => l10n.archiveSortCreated,
      ArchiveSort.expiresOn => l10n.archiveSortExpiry,
      ArchiveSort.issuedOn => l10n.archiveSortIssued,
      ArchiveSort.name => l10n.archiveSortName,
    };
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = context.colors;
    final textTheme = Theme.of(context).textTheme;

    TextStyle? label() => textTheme.labelLarge?.copyWith(
          fontWeight: FontWeight.w800,
          color: colors.secondaryText,
        );

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.screen,
          0,
          AppSpacing.screen,
          AppSpacing.screen,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.archiveFilterTitle,
              style: textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w800,
                color: colors.primaryText,
              ),
            ),
            const SizedBox(height: 16),
            Text(l10n.archiveFilterStatus, style: label()),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                ArchivePill(
                  label: l10n.filterAll,
                  selected: _status == null,
                  onTap: () => setState(() => _status = null),
                ),
                for (final status in ArchiveStatus.values)
                  ArchivePill(
                    label: statusLabel(l10n, status),
                    icon: statusIcon(status),
                    selected: _status == status,
                    onTap: () => setState(() => _status = status),
                  ),
              ],
            ),
            const SizedBox(height: 18),
            Text(l10n.archiveFilterIssued, style: label()),
            const SizedBox(height: 8),
            _RangeRow(
              range: _issued,
              onPick: _pickIssued,
              onClear: () => setState(() => _issued = null),
            ),
            const SizedBox(height: 18),
            Text(l10n.archiveFilterExpiry, style: label()),
            const SizedBox(height: 8),
            _RangeRow(
              range: _expiry,
              onPick: _pickExpiry,
              onClear: () => setState(() => _expiry = null),
            ),
            const SizedBox(height: 18),
            Text(l10n.archiveSortBy, style: label()),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final sort in ArchiveSort.values)
                  ArchivePill(
                    label: _sortLabel(l10n, sort),
                    selected: _sort == sort,
                    onTap: () => setState(() => _sort = sort),
                  ),
              ],
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                ArchivePill(
                  label: l10n.archiveSortDesc,
                  icon: Icons.arrow_downward_rounded,
                  selected: _descending,
                  onTap: () => setState(() => _descending = true),
                ),
                ArchivePill(
                  label: l10n.archiveSortAsc,
                  icon: Icons.arrow_upward_rounded,
                  selected: !_descending,
                  onTap: () => setState(() => _descending = false),
                ),
              ],
            ),
            const SizedBox(height: 22),
            Row(
              children: [
                Expanded(
                  child: OutlinedActionButton(
                    label: l10n.resetFilters,
                    icon: Icons.refresh_rounded,
                    onPressed: () => Navigator.of(context).pop(
                      widget.current.withSheet(
                        status: null,
                        issuedRange: null,
                        expiryRange: null,
                        sort: ArchiveSort.createdAt,
                        descending: true,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: GradientActionButton(
                    label: l10n.applyFilters,
                    icon: Icons.check_rounded,
                    onPressed: () => Navigator.of(context).pop(
                      widget.current.withSheet(
                        status: _status,
                        issuedRange: _issued,
                        expiryRange: _expiry,
                        sort: _sort,
                        descending: _descending,
                      ),
                    ),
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

class _RangeRow extends StatelessWidget {
  const _RangeRow({
    required this.range,
    required this.onPick,
    required this.onClear,
  });

  final ArchiveDateRange? range;
  final VoidCallback onPick;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final current = range;
    return Row(
      children: [
        Expanded(
          child: OutlinedActionButton(
            label: current == null
                ? l10n.selectDate
                : '${formatArchiveDate(context, current.start)} - '
                    '${formatArchiveDate(context, current.end)}',
            icon: Icons.date_range_rounded,
            onPressed: onPick,
          ),
        ),
        if (current != null) ...[
          const SizedBox(width: 8),
          IconButton(
            onPressed: onClear,
            icon: const Icon(Icons.close_rounded),
          ),
        ],
      ],
    );
  }
}
