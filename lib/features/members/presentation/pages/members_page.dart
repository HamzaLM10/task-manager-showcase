import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/widgets/adaptive_page_layout.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_dimens.dart';
import '../../../../core/widgets/home_waves_painter.dart';
import '../../../../core/widgets/notification_bell_button.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../domain/entities/invitation.dart';
import '../cubit/invitations_cubit.dart';
import '../cubit/items_state.dart';
import '../cubit/members_cubit.dart';
import '../cubit/positions_cubit.dart';
import '../../../../core/widgets/action_buttons.dart';
import '../widgets/invitations_tab.dart';
import '../widgets/members_sheets.dart';
import '../widgets/members_tab.dart';
import '../widgets/positions_tab.dart';

/// صفحة الأعضاء: ثلاثة تبويبات (الأعضاء، المسميات، الدعوات) بثلاثة cubits.
/// تُسجَّل كمسار فرعي داخل الـ shell (/home/team و /more/team) فيبقى
/// الشريط السفلي ظاهراً.
class MembersPage extends StatelessWidget {
  const MembersPage({super.key, required this.onOpenNotifications});

  /// يفتح صفحة الإشعارات (التنقل من الـ router حسب الفرع).
  final VoidCallback onOpenNotifications;

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthBloc>().state;
    if (auth is! AuthAuthenticated) {
      return const SizedBox.shrink();
    }

    return MultiBlocProvider(
      providers: [
        BlocProvider<MembersCubit>(
          create: (_) => getIt<MembersCubit>()..load(),
        ),
        BlocProvider<PositionsCubit>(
          create: (_) => getIt<PositionsCubit>()..load(),
        ),
        BlocProvider<InvitationsCubit>(
          create: (_) => getIt<InvitationsCubit>()..load(),
        ),
      ],
      child: _MembersView(
        // الكتابة (إضافة/تعديل/حذف) تختفي إذا كانت الشركة لا تسمح بها.
        canManage: auth.session.tenant.allowsWrites,
        currentEmail: auth.session.user.email,
        onOpenNotifications: onOpenNotifications,
      ),
    );
  }
}

class _MembersView extends StatefulWidget {
  const _MembersView({
    required this.canManage,
    required this.currentEmail,
    required this.onOpenNotifications,
  });

  final bool canManage;
  final String? currentEmail;
  final VoidCallback onOpenNotifications;

  @override
  State<_MembersView> createState() => _MembersViewState();
}

class _MembersViewState extends State<_MembersView> {
  static const int _members = 0;
  static const int _invitations = 2;

  int _tab = _members;

  void _back() {
    if (context.canPop()) {
      context.pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = context.colors;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isRtl = Directionality.of(context) == TextDirection.rtl;

    return Scaffold(
      body: Stack(
        children: [
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: 280,
            child: IgnorePointer(
              child: CustomPaint(
                painter: HomeWavesPainter(
                  primaryColor: colors.accent.withValues(
                    alpha: isDark ? 0.10 : 0.22,
                  ),
                  secondaryColor: colors.surfaceElevated.withValues(
                    alpha: isDark ? 0.35 : 0.40,
                  ),
                  mirror: !isRtl,
                ),
              ),
            ),
          ),
          SafeArea(
            bottom: false,
            child: AdaptiveHeaderBody(
              header: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.screen,
                    AppSpacing.card,
                    AppSpacing.screen,
                    0,
                  ),
                  child: _Header(
                    title: l10n.membersTitle,
                    subtitle: l10n.membersSubtitle,
                    onBack: _back,
                    onBell: widget.onOpenNotifications,
                  ),
                ),
                if (widget.canManage) ...[
                  const SizedBox(height: 18),
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.screen,
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: OutlinedActionButton(
                            label: l10n.addPosition,
                            icon: Icons.work_rounded,
                            onPressed: () => showPositionFormSheet(
                              context,
                              cubit: context.read<PositionsCubit>(),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: GradientActionButton(
                            label: l10n.addMember,
                            icon: Icons.add_rounded,
                            onPressed: () => showInviteSheet(
                              context,
                              invitations: context.read<InvitationsCubit>(),
                              positions: context.read<PositionsCubit>(),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
                const SizedBox(height: 16),
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.screen,
                  ),
                  child: BlocBuilder<InvitationsCubit, ItemsState<Invitation>>(
                    builder: (context, state) {
                      final pending = state is ItemsLoaded<Invitation>
                          ? state.items.where((i) => i.isPending).length
                          : 0;
                      return _TabSwitcher(
                        index: _tab,
                        pendingCount: pending,
                        onChanged: (value) => setState(() => _tab = value),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 16),
              ],
                  body: IndexedStack(
                    index: _tab,
                    children: [
                      MembersTab(
                        canManage: widget.canManage,
                        currentEmail: widget.currentEmail,
                        onViewAllInvitations: () =>
                            setState(() => _tab = _invitations),
                      ),
                      PositionsTab(canManage: widget.canManage),
                      InvitationsTab(canManage: widget.canManage),
                    ],
                  ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({
    required this.title,
    required this.subtitle,
    required this.onBack,
    required this.onBell,
  });

  final String title;
  final String subtitle;
  final VoidCallback onBack;
  final VoidCallback onBell;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final textTheme = Theme.of(context).textTheme;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _SquareIconButton(
          icon: Icons.arrow_back_ios_new_rounded,
          tooltip: MaterialLocalizations.of(context).backButtonTooltip,
          onPressed: onBack,
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                  color: colors.primaryText,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                subtitle,
                style: textTheme.bodySmall?.copyWith(
                  color: colors.secondaryText,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 10),
        NotificationBellButton(onPressed: onBell),
      ],
    );
  }
}

class _SquareIconButton extends StatelessWidget {
  const _SquareIconButton({
    required this.icon,
    required this.tooltip,
    required this.onPressed,
    this.round = false,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onPressed;
  final bool round;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final ShapeBorder shape = round
        ? CircleBorder(side: BorderSide(color: colors.border))
        : RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.button),
            side: BorderSide(color: colors.border),
          );

    return Tooltip(
      message: tooltip,
      child: Material(
        color: colors.surface,
        shape: shape,
        child: InkWell(
          customBorder: shape,
          onTap: onPressed,
          child: SizedBox(
            width: 46,
            height: 46,
            child: Icon(icon, size: round ? 24 : 18, color: colors.primaryText),
          ),
        ),
      ),
    );
  }
}

class _TabSwitcher extends StatelessWidget {
  const _TabSwitcher({
    required this.index,
    required this.pendingCount,
    required this.onChanged,
  });

  final int index;
  final int pendingCount;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = context.colors;

    final tabs = [
      (icon: Icons.groups_rounded, label: l10n.tabMembers, badge: 0),
      (icon: Icons.work_rounded, label: l10n.tabPositions, badge: 0),
      (
        icon: Icons.mail_outline_rounded,
        label: l10n.tabInvitations,
        badge: pendingCount,
      ),
    ];

    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: colors.backgroundSecondary,
        borderRadius: BorderRadius.circular(AppRadius.card + 4),
        border: Border.all(color: colors.border),
      ),
      child: Row(
        children: [
          for (var i = 0; i < tabs.length; i++)
            Expanded(
              child: _TabButton(
                icon: tabs[i].icon,
                label: tabs[i].label,
                badge: tabs[i].badge,
                selected: i == index,
                onTap: () => onChanged(i),
              ),
            ),
        ],
      ),
    );
  }
}

class _TabButton extends StatelessWidget {
  const _TabButton({
    required this.icon,
    required this.label,
    required this.badge,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final int badge;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final radius = BorderRadius.circular(AppRadius.card);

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
          curve: Curves.easeOut,
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 11),
          decoration: BoxDecoration(
            color: selected
                ? (isDark ? colors.surface : colors.background)
                : Colors.transparent,
            borderRadius: radius,
            border: Border.all(
              color: selected ? colors.accent : Colors.transparent,
              width: 1.4,
            ),
            boxShadow: selected
                ? [
                    BoxShadow(
                      color: colors.accent.withValues(alpha: 0.25),
                      blurRadius: 10,
                    ),
                  ]
                : null,
          ),
          child: Center(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (badge > 0) ...[
                    Container(
                      constraints: const BoxConstraints(minWidth: 20),
                      height: 20,
                      padding: const EdgeInsets.symmetric(horizontal: 5),
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: colors.accent,
                        shape: BoxShape.circle,
                      ),
                      child: Text(
                        badge > 99 ? '99+' : '$badge',
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                              color: colors.onAccent,
                              fontWeight: FontWeight.w800,
                            ),
                      ),
                    ),
                    const SizedBox(width: 6),
                  ],
                  Icon(
                    icon,
                    size: 18,
                    color: selected ? colors.accent : colors.secondaryText,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    label,
                    maxLines: 1,
                    style: Theme.of(context).textTheme.labelLarge?.copyWith(
                          fontWeight:
                              selected ? FontWeight.w800 : FontWeight.w600,
                          color: selected
                              ? colors.primaryText
                              : colors.secondaryText,
                        ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
