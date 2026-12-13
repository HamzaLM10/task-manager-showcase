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
import '../../../../core/widgets/member_avatar.dart';
import '../../../../core/widgets/state_views.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../../projects/presentation/widgets/project_section_card.dart';
import '../../domain/entities/shared_document.dart';
import '../cubit/shared_document_details_cubit.dart';
import '../widgets/shared_document_visuals.dart';

/// تفاصيل مستند مشترك: فتح الملف داخل التطبيق، معلوماته، الوصف، والمستلمون.
/// التعديل (بدون استبدال الملف) والحذف لمن يملك الكتابة.
class SharedDocumentDetailsPage extends StatelessWidget {
  const SharedDocumentDetailsPage({
    super.key,
    required this.documentId,
    required this.initial,
    required this.onEdit,
  });

  final int documentId;

  /// نسخة القائمة تُعرض فوراً؛ null عند الفتح من رابط مباشر.
  final SharedDocument? initial;
  final void Function(SharedDocument document) onEdit;

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthBloc>().state;
    if (auth is! AuthAuthenticated) {
      return const SizedBox.shrink();
    }
    return BlocProvider<SharedDocumentDetailsCubit>(
      create: (_) => getIt<SharedDocumentDetailsCubit>(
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
  final void Function(SharedDocument document) onEdit;

  @override
  State<_DetailsView> createState() => _DetailsViewState();
}

class _DetailsViewState extends State<_DetailsView> {
  Future<void> _delete(SharedDocument document) async {
    final l10n = AppLocalizations.of(context)!;
    final cubit = context.read<SharedDocumentDetailsCubit>();
    final confirmed = await confirmDialog(
      context,
      title: l10n.sharedDocDeleteTitle,
      body: l10n.sharedDocDeleteBody(document.title),
      confirmLabel: l10n.delete,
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
    showMessage(context, l10n.sharedDocDeleted);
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
    final state = context.watch<SharedDocumentDetailsCubit>().state;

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
                          l10n.sharedDocDetailsTitle,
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
                    SharedDocumentDetailsLoading() =>
                      const SingleChildScrollView(child: RowsSkeleton()),
                    SharedDocumentDetailsFailed(:final failure) =>
                      SingleChildScrollView(
                        child: ErrorRetryView(
                          failure: failure,
                          onRetry: () => context
                              .read<SharedDocumentDetailsCubit>()
                              .load(),
                        ),
                      ),
                    SharedDocumentDetailsLoaded(:final document) =>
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

  Widget _content(SharedDocument document) {
    final l10n = AppLocalizations.of(context)!;

    return RefreshIndicator(
      onRefresh: () => context.read<SharedDocumentDetailsCubit>().load(),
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
              label: l10n.sharedDocOpenFile,
              icon: Icons.open_in_new_rounded,
              onPressed: () => openAttachment(context, viewableOf(document)),
            ),
          ),
          const SizedBox(height: AppSpacing.card),
          ProjectSectionCard(
            title: l10n.sharedDocFileInfo,
            child: Column(
              children: [
                _InfoRow(
                  icon: Icons.insert_drive_file_outlined,
                  label: l10n.sharedDocFileName,
                  value: document.fileName,
                  ltr: true,
                ),
                _InfoRow(
                  icon: Icons.straighten_rounded,
                  label: l10n.sharedDocFileSize,
                  value: formatFileSize(document.sizeBytes),
                ),
                _InfoRow(
                  icon: Icons.event_available_rounded,
                  label: l10n.sharedDocPublishedAt,
                  value: formatDocumentDate(context, document.publishedAt),
                ),
                _InfoRow(
                  icon: Icons.update_rounded,
                  label: l10n.sharedDocUpdatedAt,
                  value: formatDocumentDate(context, document.updatedAt),
                ),
              ],
            ),
          ),
          if (document.description != null) ...[
            const SizedBox(height: AppSpacing.card),
            ProjectSectionCard(
              title: l10n.sharedDocDescriptionTitle,
              child: SelectableText(
                document.description!,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: context.colors.primaryText,
                      height: 1.6,
                    ),
              ),
            ),
          ],
          const SizedBox(height: AppSpacing.card),
          _RecipientsCard(document: document),
          if (widget.canManage) ...[
            const SizedBox(height: AppSpacing.section),
            SizedBox(
              width: double.infinity,
              child: OutlinedActionButton(
                label: l10n.sharedDocEdit,
                icon: Icons.edit_rounded,
                onPressed: () => widget.onEdit(document),
              ),
            ),
            const SizedBox(height: 8),
            TextButton.icon(
              onPressed: () => _delete(document),
              style: TextButton.styleFrom(
                foregroundColor: context.colors.danger,
              ),
              icon: const Icon(Icons.delete_outline_rounded),
              label: Text(l10n.sharedDocDelete),
            ),
          ],
        ],
      ),
    );
  }
}

class _HeaderCard extends StatelessWidget {
  const _HeaderCard({required this.document});

  final SharedDocument document;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = context.colors;
    final textTheme = Theme.of(context).textTheme;
    final size = formatFileSize(document.sizeBytes);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.card + 4),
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
                width: 60,
                height: 60,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: LinearGradient(
                    colors: [colors.accent, colors.primary],
                  ),
                ),
                child: Icon(
                  categoryIcon(document.category),
                  size: 30,
                  color: colors.onPrimary,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Text(
                  document.title,
                  style: textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w800,
                    color: colors.primaryText,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _Chip(
                icon: categoryIcon(document.category),
                label: categoryLabel(l10n, document.category),
                color: categoryColor(colors, document.category),
              ),
              if (size.isNotEmpty)
                _Chip(
                  icon: Icons.straighten_rounded,
                  label: size,
                  color: colors.secondaryText,
                ),
              _Chip(
                icon: audienceIcon(document.audience),
                label: audienceLabel(l10n, document),
                color: colors.success,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip({required this.icon, required this.label, required this.color});

  final IconData icon;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: color),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              label,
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
  });

  final IconData icon;
  final String label;
  final String value;
  final bool ltr;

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
                color: colors.primaryText,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _RecipientsCard extends StatelessWidget {
  const _RecipientsCard({required this.document});

  final SharedDocument document;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = context.colors;
    final textTheme = Theme.of(context).textTheme;

    if (document.audience == SharedDocumentAudience.all) {
      return ProjectSectionCard(
        title: l10n.announcementRecipientsTitle,
        child: Row(
          children: [
            Icon(Icons.groups_rounded, color: colors.success),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                l10n.announcementAudienceAllHint,
                style: textTheme.bodyMedium?.copyWith(
                  color: colors.secondaryText,
                ),
              ),
            ),
          ],
        ),
      );
    }

    return ProjectSectionCard(
      title: l10n.announcementRecipientsTitle,
      count: document.recipients.length,
      child: document.recipients.isEmpty
          ? Text(
              l10n.announcementNoRecipients,
              style: textTheme.bodyMedium?.copyWith(
                color: colors.secondaryText,
              ),
            )
          : Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final person in document.recipients)
                  Container(
                    padding: const EdgeInsetsDirectional.only(
                      start: 4,
                      end: 12,
                      top: 4,
                      bottom: 4,
                    ),
                    decoration: BoxDecoration(
                      color: colors.surfaceElevated.withValues(alpha: 0.4),
                      borderRadius: BorderRadius.circular(24),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        MemberAvatar(name: person.name, size: 26),
                        const SizedBox(width: 8),
                        Text(
                          person.name,
                          style: textTheme.labelLarge?.copyWith(
                            fontWeight: FontWeight.w700,
                            color: colors.primaryText,
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
    );
  }
}
