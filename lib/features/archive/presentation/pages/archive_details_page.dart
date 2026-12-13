import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/files/attachment_opener.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_dimens.dart';
import '../../../../core/widgets/action_buttons.dart';
import '../../../../core/widgets/app_feedback.dart';
import '../../../../core/widgets/home_waves_painter.dart';
import '../../../../core/widgets/state_views.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../../projects/presentation/widgets/project_section_card.dart';
import '../../domain/entities/archive_document.dart';
import '../cubit/archive_details_cubit.dart';
import '../widgets/archive_actions.dart';
import '../widgets/archive_visuals.dart';

/// تفاصيل مستند أرشيف: رأس بأيقونة الملف، فتح الملف وتنزيله، معلومات المستند،
/// الملاحظات. التعديل والحذف (إلى السلة) لمن يملك الكتابة.
class ArchiveDetailsPage extends StatelessWidget {
  const ArchiveDetailsPage({
    super.key,
    required this.documentId,
    required this.initial,
    required this.onEdit,
  });

  final int documentId;

  /// نسخة القائمة تُعرض فوراً؛ null عند الفتح من رابط مباشر.
  final ArchiveDocument? initial;
  final void Function(ArchiveDocument document) onEdit;

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthBloc>().state;
    if (auth is! AuthAuthenticated) {
      return const SizedBox.shrink();
    }
    return BlocProvider<ArchiveDetailsCubit>(
      create: (_) => getIt<ArchiveDetailsCubit>(
        param1: documentId,
        param2: initial,
      )..load(),
      child: _DetailsView(
        canManage: auth.session.tenant.allowsWrites,
        onEdit: onEdit,
      ),
    );
  }
}

class _DetailsView extends StatefulWidget {
  const _DetailsView({required this.canManage, required this.onEdit});

  final bool canManage;
  final void Function(ArchiveDocument document) onEdit;

  @override
  State<_DetailsView> createState() => _DetailsViewState();
}

class _DetailsViewState extends State<_DetailsView> {
  Future<void> _delete(ArchiveDocument document) async {
    final l10n = AppLocalizations.of(context)!;
    final cubit = context.read<ArchiveDetailsCubit>();
    final confirmed = await confirmDialog(
      context,
      title: l10n.archiveDeleteTitle,
      body: l10n.archiveDeleteBody(document.name),
      confirmLabel: l10n.archiveDelete,
      destructive: true,
    );
    if (!confirmed || !mounted) {
      return;
    }
    final failure = await cubit.delete();
    if (!mounted) {
      return;
    }
    if (failure != null) {
      showFailure(context, failure);
      return;
    }
    showMessage(context, l10n.archiveDeleted);
    if (context.canPop()) {
      context.pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = context.colors;
    final textTheme = Theme.of(context).textTheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isRtl = Directionality.of(context) == TextDirection.rtl;
    final state = context.watch<ArchiveDetailsCubit>().state;

    return Scaffold(
      body: Stack(
        children: [
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: 240,
            child: IgnorePointer(
              child: CustomPaint(
                painter: HomeWavesPainter(
                  primaryColor:
                      colors.accent.withValues(alpha: isDark ? 0.10 : 0.22),
                  secondaryColor: colors.surfaceElevated
                      .withValues(alpha: isDark ? 0.35 : 0.40),
                  mirror: !isRtl,
                ),
              ),
            ),
          ),
          SafeArea(
            bottom: false,
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.screen,
                    AppSpacing.card,
                    AppSpacing.screen,
                    0,
                  ),
                  child: Row(
                    children: [
                      Material(
                        color: colors.surface,
                        shape: CircleBorder(
                          side: BorderSide(color: colors.border),
                        ),
                        child: InkWell(
                          customBorder: const CircleBorder(),
                          onTap: () {
                            if (context.canPop()) {
                              context.pop();
                            }
                          },
                          child: SizedBox(
                            width: 46,
                            height: 46,
                            child: Icon(
                              Icons.arrow_back_ios_new_rounded,
                              size: 18,
                              color: colors.primaryText,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Text(
                          l10n.archiveDetailsTitle,
                          style: textTheme.headlineSmall?.copyWith(
                            fontWeight: FontWeight.w800,
                            color: colors.primaryText,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                Expanded(
                  child: switch (state) {
                    ArchiveDetailsLoading() =>
                      const SingleChildScrollView(child: RowsSkeleton()),
                    ArchiveDetailsFailed(:final failure) =>
                      SingleChildScrollView(
                        child: ErrorRetryView(
                          failure: failure,
                          onRetry: () =>
                              context.read<ArchiveDetailsCubit>().load(),
                        ),
                      ),
                    ArchiveDetailsLoaded(:final document) =>
                      _content(document),
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _content(ArchiveDocument document) {
    final l10n = AppLocalizations.of(context)!;
    final remaining = remainingLabel(l10n, document);

    return RefreshIndicator(
      onRefresh: () => context.read<ArchiveDetailsCubit>().load(),
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.screen,
          4,
          AppSpacing.screen,
          32,
        ),
        children: [
          _HeaderCard(document: document),
          const SizedBox(height: AppSpacing.card),
          SizedBox(
            width: double.infinity,
            child: GradientActionButton(
              label: l10n.archiveOpenFile,
              icon: Icons.open_in_new_rounded,
              onPressed: () => openAttachment(context, viewableOf(document)),
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              if (widget.canManage) ...[
                Expanded(
                  child: OutlinedActionButton(
                    label: l10n.edit,
                    icon: Icons.edit_rounded,
                    onPressed: () => widget.onEdit(document),
                  ),
                ),
                const SizedBox(width: 10),
              ],
              Expanded(
                child: OutlinedActionButton(
                  label: l10n.archiveDownload,
                  icon: Icons.download_rounded,
                  onPressed: () =>
                      downloadArchiveFile(context, viewableOf(document)),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.card),
          ProjectSectionCard(
            title: l10n.archiveInfoTitle,
            child: Column(
              children: [
                _InfoRow(
                  icon: Icons.title_rounded,
                  label: l10n.archiveFieldName,
                  value: document.name,
                ),
                if (document.referenceNumber != null)
                  _InfoRow(
                    icon: Icons.tag_rounded,
                    label: l10n.archiveFieldReference,
                    value: document.referenceNumber!,
                    ltr: true,
                  ),
                _InfoRow(
                  icon: Icons.folder_rounded,
                  label: l10n.archiveFieldCategory,
                  value: document.category?.name ?? l10n.archiveUncategorized,
                ),
                if (document.issuingAuthority != null)
                  _InfoRow(
                    icon: Icons.account_balance_rounded,
                    label: l10n.archiveFieldAuthority,
                    value: document.issuingAuthority!,
                  ),
                _InfoRow(
                  icon: Icons.event_available_rounded,
                  label: l10n.archiveFieldIssued,
                  value: formatArchiveDate(context, document.issuedOn),
                ),
                _InfoRow(
                  icon: Icons.event_busy_rounded,
                  label: l10n.archiveFieldExpires,
                  value: document.isPermanent
                      ? l10n.archivePermanentValue
                      : formatArchiveDate(context, document.expiresOn),
                ),
                _InfoRow(
                  icon: statusIcon(document.status),
                  label: l10n.archiveFieldStatus,
                  value: remaining == null
                      ? statusLabel(l10n, document.status)
                      : '${statusLabel(l10n, document.status)} • $remaining',
                  valueColor: statusColor(context.colors, document.status),
                ),
                if (!document.isPermanent && document.notifyBeforeDays != null)
                  _InfoRow(
                    icon: Icons.notifications_active_outlined,
                    label: l10n.archiveFieldNotify,
                    value: l10n.archiveNotifyDays(document.notifyBeforeDays!),
                  ),
                if (document.uploadedBy != null)
                  _InfoRow(
                    icon: Icons.person_outline_rounded,
                    label: l10n.archiveFieldUploadedBy,
                    value: document.uploadedBy!.name,
                  ),
                _InfoRow(
                  icon: Icons.update_rounded,
                  label: l10n.archiveFieldAdded,
                  value: formatArchiveDateTime(context, document.createdAt),
                ),
                _InfoRow(
                  icon: Icons.insert_drive_file_outlined,
                  label: l10n.archiveFieldFile,
                  value: document.file.name,
                  ltr: true,
                ),
              ],
            ),
          ),
          if (document.notes != null) ...[
            const SizedBox(height: AppSpacing.card),
            ProjectSectionCard(
              title: l10n.archiveNotesTitle,
              child: SelectableText(
                document.notes!,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: context.colors.primaryText,
                      height: 1.6,
                    ),
              ),
            ),
          ],
          if (widget.canManage) ...[
            const SizedBox(height: AppSpacing.section),
            TextButton.icon(
              onPressed: () => _delete(document),
              style: TextButton.styleFrom(
                foregroundColor: context.colors.danger,
              ),
              icon: const Icon(Icons.delete_outline_rounded),
              label: Text(l10n.archiveDelete),
            ),
          ],
        ],
      ),
    );
  }
}

class _HeaderCard extends StatelessWidget {
  const _HeaderCard({required this.document});

  final ArchiveDocument document;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final textTheme = Theme.of(context).textTheme;
    final type = document.file.type;
    final tint = fileTypeColor(colors, type);
    final size = formatFileSize(document.file.sizeBytes);
    final ext = extensionLabel(document.file);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.card + 4),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(AppRadius.card + 4),
        border: Border.all(color: colors.border),
      ),
      child: Column(
        children: [
          Container(
            width: 96,
            height: 112,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(18),
              color: tint.withValues(alpha: 0.16),
              border: Border.all(color: tint.withValues(alpha: 0.35)),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(fileTypeIcon(type), size: 48, color: tint),
                if (ext.isNotEmpty) ...[
                  const SizedBox(height: 6),
                  Text(
                    ext,
                    style: textTheme.labelLarge?.copyWith(
                      fontWeight: FontWeight.w900,
                      color: tint,
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 14),
          Text(
            document.name,
            textAlign: TextAlign.center,
            style: textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w800,
              color: colors.primaryText,
            ),
          ),
          if (size.isNotEmpty || ext.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(
              [if (size.isNotEmpty) size, if (ext.isNotEmpty) ext]
                  .join('  •  '),
              style: textTheme.bodySmall?.copyWith(
                color: colors.secondaryText,
              ),
            ),
          ],
          const SizedBox(height: 12),
          _StatusChip(document: document),
        ],
      ),
    );
  }
}

class _StatusChip extends StatelessWidget {
  const _StatusChip({required this.document});

  final ArchiveDocument document;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final color = statusColor(context.colors, document.status);
    final remaining = remainingLabel(l10n, document);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(statusIcon(document.status), size: 16, color: color),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              remaining == null
                  ? statusLabel(l10n, document.status)
                  : '${statusLabel(l10n, document.status)}  •  $remaining',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.labelMedium?.copyWith(
                    color: color,
                    fontWeight: FontWeight.w800,
                  ),
            ),
          ),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
    this.ltr = false,
    this.valueColor,
  });

  final IconData icon;
  final String label;
  final String value;
  final bool ltr;
  final Color? valueColor;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final textTheme = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18, color: colors.secondaryText),
          const SizedBox(width: 10),
          Text(
            label,
            style: textTheme.bodySmall?.copyWith(color: colors.secondaryText),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.end,
              textDirection: ltr ? TextDirection.ltr : null,
              style: textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w700,
                color: valueColor ?? colors.primaryText,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
