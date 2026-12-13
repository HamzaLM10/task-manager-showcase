import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/localization/locale_cubit.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_dimens.dart';
import '../../../../core/theme/theme_cubit.dart';
import '../../../../core/widgets/language_picker.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../auth/domain/entities/tenant.dart';
import '../../../auth/domain/entities/user.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../../auth/presentation/widgets/biometric_login_tile.dart';

/// تبويب "المزيد": الحساب، المظهر، بقية الأقسام (قريباً)، تسجيل الخروج.
class MorePage extends StatelessWidget {
  const MorePage({
    super.key,
    required this.onOpenTeam,
    required this.onOpenRoles,
    required this.onOpenAnnouncements,
    required this.onOpenSharedDocuments,
    required this.onOpenArchive,
    required this.onOpenTicketRequests,
    required this.onOpenWorkReports,
    required this.onOpenAuditLogs,
    required this.onOpenNotifications,
  });

  /// فتح صفحة التعاميم.
  final VoidCallback onOpenAnnouncements;

  /// فتح صفحة الملفات المشتركة.
  final VoidCallback onOpenSharedDocuments;

  /// فتح صفحة الأرشيف الإلكتروني.
  final VoidCallback onOpenArchive;
  final VoidCallback onOpenTicketRequests;
  final VoidCallback onOpenWorkReports;
  final VoidCallback onOpenAuditLogs;

  /// فتح صفحة الأدوار والصلاحيات.
  final VoidCallback onOpenRoles;

  /// فتح صفحة الأعضاء. يأتي من الـ router حتى لا تعتمد الـ feature عليه.
  final VoidCallback onOpenTeam;

  /// يفتح صفحة الإشعارات (التنقل من الـ router).
  final VoidCallback onOpenNotifications;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final auth = context.watch<AuthBloc>().state;
    if (auth is! AuthAuthenticated) {
      return const SizedBox.shrink();
    }
    final user = auth.session.user;
    final tenant = auth.session.tenant;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.navMore)),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.screen),
        children: [
          _ProfileCard(user: user, tenant: tenant),
          const SizedBox(height: AppSpacing.section),
          _SectionTitle(l10n.sectionAppearance),
          const _ThemeSelector(),
          const SizedBox(height: 12),
          const _LanguageTile(),
          const SizedBox(height: 12),
          const BiometricLoginTile(),
          const SizedBox(height: AppSpacing.section),
          _SectionTitle(l10n.sectionSections),
          _SectionsCard(
            tenant: tenant,
            onOpenTeam: onOpenTeam,
            onOpenRoles: onOpenRoles,
            onOpenAnnouncements: onOpenAnnouncements,
            onOpenSharedDocuments: onOpenSharedDocuments,
            onOpenArchive: onOpenArchive,
            onOpenTicketRequests: onOpenTicketRequests,
            onOpenWorkReports: onOpenWorkReports,
            onOpenAuditLogs: onOpenAuditLogs,
            onOpenNotifications: onOpenNotifications,
          ),
          const SizedBox(height: AppSpacing.section),
          OutlinedButton.icon(
            onPressed: () => _confirmSignOut(context),
            icon: const Icon(Icons.logout_rounded),
            label: Text(l10n.signOut),
          ),
          const SizedBox(height: AppSpacing.section),
        ],
      ),
    );
  }

  Future<void> _confirmSignOut(BuildContext context) async {
    final l10n = AppLocalizations.of(context)!;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.signOutConfirmTitle),
        content: Text(l10n.signOutConfirmBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(l10n.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(l10n.signOut),
          ),
        ],
      ),
    );
    if (confirmed == true && context.mounted) {
      context.read<AuthBloc>().add(const AuthLogoutRequested());
    }
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Text(
        text,
        style: Theme.of(context).textTheme.labelLarge?.copyWith(
              color: context.colors.secondaryText,
              fontWeight: FontWeight.w700,
            ),
      ),
    );
  }
}

class _ProfileCard extends StatelessWidget {
  const _ProfileCard({required this.user, required this.tenant});

  final User user;
  final Tenant tenant;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final textTheme = Theme.of(context).textTheme;
    final avatar = user.avatarUrl;
    final initial = user.name.trim().isEmpty
        ? '?'
        : String.fromCharCode(user.name.trim().runes.first).toUpperCase();

    final fallback = Container(
      width: 56,
      height: 56,
      alignment: Alignment.center,
      color: colors.surfaceElevated,
      child: Text(initial, style: textTheme.titleLarge),
    );

    return Container(
      padding: const EdgeInsets.all(AppSpacing.card + 2),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(AppRadius.card + 4),
        border: Border.all(color: colors.border),
      ),
      child: Row(
        children: [
          ClipOval(
            child: avatar == null || avatar.isEmpty
                ? fallback
                : Image.network(
                    avatar,
                    width: 56,
                    height: 56,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) => fallback,
                  ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  user.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  tenant.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: textTheme.bodyMedium?.copyWith(
                    color: colors.secondaryText,
                  ),
                ),
                if (user.email != null) ...[
                  const SizedBox(height: 2),
                  Text(
                    user.email!,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: textTheme.labelMedium?.copyWith(
                      color: colors.secondaryText,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ThemeSelector extends StatelessWidget {
  const _ThemeSelector();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final mode = context.watch<ThemeCubit>().state;

    return SegmentedButton<ThemeMode>(
      showSelectedIcon: false,
      segments: [
        ButtonSegment(
          value: ThemeMode.light,
          icon: const Icon(Icons.light_mode_outlined),
          label: Text(l10n.optionLight),
        ),
        ButtonSegment(
          value: ThemeMode.dark,
          icon: const Icon(Icons.dark_mode_outlined),
          label: Text(l10n.optionDark),
        ),
        ButtonSegment(
          value: ThemeMode.system,
          icon: const Icon(Icons.brightness_auto_outlined),
          label: Text(l10n.optionSystem),
        ),
      ],
      selected: {mode},
      onSelectionChanged: (selection) {
        context.read<ThemeCubit>().setThemeMode(selection.first);
      },
    );
  }
}

/// صف "اللغة": يعرض الاختيار الحالي ويفتح ورقة الاختيار.
class _LanguageTile extends StatelessWidget {
  const _LanguageTile();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = context.colors;
    final textTheme = Theme.of(context).textTheme;
    final locale = context.watch<LocaleCubit>().state;

    return Material(
      color: colors.surface,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.card + 4),
        side: BorderSide(color: colors.border),
      ),
      child: InkWell(
        onTap: () => showLanguageSheet(context),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          child: Row(
            children: [
              Icon(Icons.translate_rounded, color: colors.primary),
              const SizedBox(width: 16),
              Expanded(
                child: Text(l10n.languageTitle, style: textTheme.titleSmall),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: colors.accent.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  currentLanguageLabel(l10n, locale),
                  style: textTheme.labelMedium?.copyWith(
                    color: colors.primaryText,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Icon(
                Icons.arrow_forward_ios_rounded,
                size: 16,
                color: colors.secondaryText,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MoreItem {
  const _MoreItem({
    required this.icon,
    required this.label,
    this.feature,
    this.onTap,
  });

  final IconData icon;
  final String label;

  /// غير null يعني أن القسم جاهز ويُفتح عند الضغط، وإلا يظهر "قريباً".
  final VoidCallback? onTap;

  /// كود الميزة في tenant.features. null يعني متاحة دائماً.
  final String? feature;
}

class _SectionsCard extends StatelessWidget {
  const _SectionsCard({
    required this.tenant,
    required this.onOpenTeam,
    required this.onOpenRoles,
    required this.onOpenAnnouncements,
    required this.onOpenSharedDocuments,
    required this.onOpenArchive,
    required this.onOpenTicketRequests,
    required this.onOpenWorkReports,
    required this.onOpenAuditLogs,
    required this.onOpenNotifications,
  });

  final Tenant tenant;
  final VoidCallback onOpenTeam;
  final VoidCallback onOpenRoles;
  final VoidCallback onOpenAnnouncements;
  final VoidCallback onOpenSharedDocuments;
  final VoidCallback onOpenArchive;
  final VoidCallback onOpenTicketRequests;
  final VoidCallback onOpenWorkReports;
  final VoidCallback onOpenAuditLogs;
  final VoidCallback onOpenNotifications;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = context.colors;

    final all = [
      _MoreItem(
        icon: Icons.groups_rounded,
        label: l10n.moreTeam,
        onTap: onOpenTeam,
      ),
      _MoreItem(
        icon: Icons.admin_panel_settings_rounded,
        label: l10n.moreRoles,
        onTap: onOpenRoles,
      ),
      _MoreItem(
        icon: Icons.notifications_rounded,
        label: l10n.notifications,
        onTap: onOpenNotifications,
      ),
      _MoreItem(
        icon: Icons.inbox_rounded,
        label: l10n.moreTicketRequests,
        feature: 'ticket_requests',
        onTap: onOpenTicketRequests,
      ),
      _MoreItem(
        icon: Icons.campaign_rounded,
        label: l10n.moreAnnouncements,
        feature: 'announcements',
        onTap: onOpenAnnouncements,
      ),
      _MoreItem(
        icon: Icons.folder_copy_rounded,
        label: l10n.moreSharedFiles,
        feature: 'shared_documents',
        onTap: onOpenSharedDocuments,
      ),
      _MoreItem(
        icon: Icons.inventory_2_rounded,
        label: l10n.moreArchive,
        feature: 'electronic_archive',
        onTap: onOpenArchive,
      ),
      _MoreItem(
        icon: Icons.description_rounded,
        label: l10n.moreWorkReports,
        feature: 'work_reports',
        onTap: onOpenWorkReports,
      ),
      _MoreItem(
        icon: Icons.public_rounded,
        label: l10n.morePlatforms,
        feature: 'platforms',
      ),
      _MoreItem(
        icon: Icons.history_rounded,
        label: l10n.moreAuditLogs,
        feature: 'audit_logs',
        onTap: onOpenAuditLogs,
      ),
    ];
    final items = all
        .where((item) => item.feature == null || tenant.hasFeature(item.feature!))
        .toList();

    return Material(
      color: colors.surface,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.card + 4),
        side: BorderSide(color: colors.border),
      ),
      child: Column(
        children: [
          for (var i = 0; i < items.length; i++) ...[
            if (i > 0) const Divider(indent: 56, endIndent: 16),
            items[i].onTap == null
                ? _SoonTile(item: items[i], soonLabel: l10n.comingSoon)
                : _LinkTile(item: items[i]),
          ],
        ],
      ),
    );
  }
}

class _SoonTile extends StatelessWidget {
  const _SoonTile({required this.item, required this.soonLabel});

  final _MoreItem item;
  final String soonLabel;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final textTheme = Theme.of(context).textTheme;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Row(
        children: [
          Icon(item.icon, color: colors.primary),
          const SizedBox(width: 16),
          Expanded(child: Text(item.label, style: textTheme.titleSmall)),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: colors.accent.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              soonLabel,
              style: textTheme.labelSmall?.copyWith(
                color: colors.primaryText,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// قسم جاهز: يُفتح عند الضغط ويعرض سهماً بدل "قريباً".
class _LinkTile extends StatelessWidget {
  const _LinkTile({required this.item});

  final _MoreItem item;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final textTheme = Theme.of(context).textTheme;

    return InkWell(
      onTap: item.onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          children: [
            Icon(item.icon, color: colors.primary),
            const SizedBox(width: 16),
            Expanded(child: Text(item.label, style: textTheme.titleSmall)),
            Icon(
              Icons.arrow_forward_ios_rounded,
              size: 16,
              color: colors.secondaryText,
            ),
          ],
        ),
      ),
    );
  }
}
