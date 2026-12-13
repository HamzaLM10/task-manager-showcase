import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/widgets/notification_bell_button.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_dimens.dart';
import '../../../../core/widgets/action_buttons.dart';
import '../../../../core/widgets/adaptive_page_layout.dart';
import '../../../../core/widgets/app_feedback.dart';
import '../../../../core/widgets/home_waves_painter.dart';
import '../../../../core/widgets/state_views.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../../members/presentation/cubit/items_state.dart';
import '../../domain/entities/announcement.dart';
import '../cubit/announcements_cubit.dart';
import '../widgets/announcement_card.dart';

enum _AudienceFilter { all, everyone, selected }

/// قائمة التعاميم: بحث محلي وشرائح فئة المستلمين وبطاقات. مسار فرعي داخل
/// الـ shell فيبقى الشريط السفلي ظاهراً.
class AnnouncementsPage extends StatelessWidget {
  const AnnouncementsPage({
    super.key,
    required this.onOpen,
    required this.onNew,
    required this.onOpenNotifications,
  });

  final void Function(Announcement announcement) onOpen;
  final VoidCallback onNew;
  final VoidCallback onOpenNotifications;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final auth = context.watch<AuthBloc>().state;
    if (auth is! AuthAuthenticated) {
      return const SizedBox.shrink();
    }
    final tenant = auth.session.tenant;
    if (!tenant.hasFeature('announcements')) {
      return Scaffold(
        body: SafeArea(
          child: Center(
            child: EmptyStateView(
              icon: Icons.lock_outline_rounded,
              message: l10n.featureUnavailable,
            ),
          ),
        ),
      );
    }
    return BlocProvider<AnnouncementsCubit>(
      create: (_) => getIt<AnnouncementsCubit>()..load(),
      child: _AnnouncementsView(
        canManage: tenant.allowsWrites,
        onOpen: onOpen,
        onNew: onNew,
        onOpenNotifications: onOpenNotifications,
      ),
    );
  }
}

class _AnnouncementsView extends StatefulWidget {
  const _AnnouncementsView({
    required this.canManage,
    required this.onOpen,
    required this.onNew,
    required this.onOpenNotifications,
  });

  final bool canManage;
  final void Function(Announcement announcement) onOpen;
  final VoidCallback onNew;
  final VoidCallback onOpenNotifications;

  @override
  State<_AnnouncementsView> createState() => _AnnouncementsViewState();
}

class _AnnouncementsViewState extends State<_AnnouncementsView> {
  final TextEditingController _search = TextEditingController();
  _AudienceFilter _filter = _AudienceFilter.all;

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

  List<Announcement> _visible(List<Announcement> items) {
    final needle = _search.text.trim().toLowerCase();
    final list = [
      for (final a in items)
        if ((_filter == _AudienceFilter.all ||
                (_filter == _AudienceFilter.everyone &&
                    a.audience == AnnouncementAudience.allEmployees) ||
                (_filter == _AudienceFilter.selected &&
                    a.audience == AnnouncementAudience.selectedEmployees)) &&
            (needle.isEmpty ||
                a.title.toLowerCase().contains(needle) ||
                a.body.toLowerCase().contains(needle)))
          a,
    ];
    // الأحدث أولاً.
    list.sort((a, b) {
      final x = a.createdAt;
      final y = b.createdAt;
      if (x == null || y == null) {
        return b.id.compareTo(a.id);
      }
      return y.compareTo(x);
    });
    return list;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = context.colors;
    final textTheme = Theme.of(context).textTheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isRtl = Directionality.of(context) == TextDirection.rtl;

    return Scaffold(
      body: Stack(
        children: [
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: 260,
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
            child: AdaptiveHeaderBody(
              header: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.screen,
                    AppSpacing.card,
                    AppSpacing.screen,
                    0,
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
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
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              l10n.announcementsTitle,
                              style: textTheme.headlineSmall?.copyWith(
                                fontWeight: FontWeight.w800,
                                color: colors.primaryText,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              l10n.announcementsSubtitle,
                              style: textTheme.bodySmall?.copyWith(
                                color: colors.secondaryText,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 10),
                      NotificationBellButton(
                        onPressed: widget.onOpenNotifications,
                      ),
                    ],
                  ),
                ),
                if (widget.canManage) ...[
                  const SizedBox(height: 16),
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.screen,
                    ),
                    child: SizedBox(
                      width: double.infinity,
                      child: GradientActionButton(
                        label: l10n.newAnnouncement,
                        icon: Icons.add_rounded,
                        onPressed: widget.onNew,
                      ),
                    ),
                  ),
                ],
                const SizedBox(height: 14),
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.screen,
                  ),
                  child: TextField(
                    controller: _search,
                    textInputAction: TextInputAction.search,
                    decoration: InputDecoration(
                      hintText: l10n.searchAnnouncementsHint,
                      prefixIcon: const Icon(Icons.search_rounded),
                      suffixIcon: _search.text.isEmpty
                          ? null
                          : IconButton(
                              icon: const Icon(Icons.close_rounded),
                              onPressed: _search.clear,
                            ),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.screen,
                  ),
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        _Pill(
                          label: l10n.filterAll,
                          selected: _filter == _AudienceFilter.all,
                          onTap: () =>
                              setState(() => _filter = _AudienceFilter.all),
                        ),
                        const SizedBox(width: 8),
                        _Pill(
                          label: l10n.announcementAudienceAll,
                          icon: Icons.groups_rounded,
                          selected: _filter == _AudienceFilter.everyone,
                          onTap: () => setState(
                            () => _filter = _AudienceFilter.everyone,
                          ),
                        ),
                        const SizedBox(width: 8),
                        _Pill(
                          label: l10n.announcementAudienceSelected,
                          icon: Icons.group_rounded,
                          selected: _filter == _AudienceFilter.selected,
                          onTap: () => setState(
                            () => _filter = _AudienceFilter.selected,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 12),
              ],
                  body: BlocConsumer<AnnouncementsCubit,
                      ItemsState<Announcement>>(
                    listenWhen: (previous, current) =>
                        current is ItemsLoaded<Announcement> &&
                        current.refreshFailure != null &&
                        (previous is! ItemsLoaded<Announcement> ||
                            previous.failureTick != current.failureTick),
                    listener: (context, state) {
                      if (state is ItemsLoaded<Announcement> &&
                          state.refreshFailure != null) {
                        showFailure(context, state.refreshFailure!);
                      }
                    },
                    builder: (context, state) {
                      return switch (state) {
                        ItemsLoading<Announcement>() =>
                          const SingleChildScrollView(child: RowsSkeleton()),
                        ItemsFailed<Announcement>(:final failure) =>
                          SingleChildScrollView(
                            child: ErrorRetryView(
                              failure: failure,
                              onRetry: () =>
                                  context.read<AnnouncementsCubit>().load(),
                            ),
                          ),
                        final ItemsLoaded<Announcement> loaded =>
                          _buildList(context, loaded),
                      };
                    },
                  ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildList(BuildContext context, ItemsLoaded<Announcement> state) {
    final l10n = AppLocalizations.of(context)!;
    final list = _visible(state.items);

    return Column(
      children: [
        if (state.isRefreshing) const LinearProgressIndicator(minHeight: 2),
        Expanded(
          child: RefreshIndicator(
            onRefresh: () => context.read<AnnouncementsCubit>().refresh(),
            child: list.isEmpty
                ? ListView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    children: [
                      const SizedBox(height: 40),
                      EmptyStateView(
                        icon: state.items.isEmpty
                            ? Icons.campaign_outlined
                            : Icons.search_off_rounded,
                        message: state.items.isEmpty
                            ? l10n.announcementsEmpty
                            : l10n.announcementsNoResults,
                      ),
                    ],
                  )
                : ListView.separated(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.screen,
                      4,
                      AppSpacing.screen,
                      32,
                    ),
                    itemCount: list.length,
                    separatorBuilder: (_, __) =>
                        const SizedBox(height: AppSpacing.card),
                    itemBuilder: (context, index) {
                      final item = list[index];
                      return AnnouncementCard(
                        key: ValueKey(item.id),
                        announcement: item,
                        onTap: () => widget.onOpen(item),
                      );
                    },
                  ),
          ),
        ),
      ],
    );
  }
}

class _Pill extends StatelessWidget {
  const _Pill({
    required this.label,
    required this.selected,
    required this.onTap,
    this.icon,
  });

  final String label;
  final IconData? icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Material(
      color: selected
          ? colors.primary
          : colors.surfaceElevated.withValues(alpha: 0.5),
      shape: const StadiumBorder(),
      child: InkWell(
        customBorder: const StadiumBorder(),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (icon != null) ...[
                Icon(
                  icon,
                  size: 16,
                  color: selected ? colors.onPrimary : colors.primary,
                ),
                const SizedBox(width: 6),
              ],
              Text(
                label,
                style: Theme.of(context).textTheme.labelLarge?.copyWith(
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
