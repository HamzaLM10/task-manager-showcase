import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_dimens.dart';
import '../../../../core/widgets/app_feedback.dart';
import '../../../../core/widgets/home_waves_painter.dart';
import '../../../../core/widgets/state_views.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../../members/presentation/cubit/items_state.dart';
import '../../domain/entities/role.dart';
import '../../domain/entities/role_tree.dart';
import '../cubit/roles_cubit.dart';
import '../widgets/role_tree_tile.dart';

/// صفحة الأدوار: شجرة هرمية قابلة للبحث والطي. تُسجَّل كمسار فرعي داخل
/// الـ shell فيبقى الشريط السفلي ظاهراً.
class RolesPage extends StatelessWidget {
  const RolesPage({
    super.key,
    required this.onOpenRole,
    required this.onNewRole,
  });

  final void Function(Role role) onOpenRole;
  final VoidCallback onNewRole;

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthBloc>().state;
    if (auth is! AuthAuthenticated) {
      return const SizedBox.shrink();
    }
    return BlocProvider<RolesCubit>(
      create: (_) => getIt<RolesCubit>()..load(),
      child: _RolesView(
        canManage: auth.session.tenant.allowsWrites,
        onOpenRole: onOpenRole,
        onNewRole: onNewRole,
      ),
    );
  }
}

class _RolesView extends StatefulWidget {
  const _RolesView({
    required this.canManage,
    required this.onOpenRole,
    required this.onNewRole,
  });

  final bool canManage;
  final void Function(Role role) onOpenRole;
  final VoidCallback onNewRole;

  @override
  State<_RolesView> createState() => _RolesViewState();
}

class _RolesViewState extends State<_RolesView> {
  final TextEditingController _search = TextEditingController();
  final Set<int> _collapsed = {};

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

  void _toggle(int id) {
    setState(() {
      if (!_collapsed.remove(id)) {
        _collapsed.add(id);
      }
    });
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
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _CircleButton(
                        icon: Icons.arrow_back_ios_new_rounded,
                        tooltip:
                            MaterialLocalizations.of(context).backButtonTooltip,
                        onPressed: () {
                          if (context.canPop()) {
                            context.pop();
                          }
                        },
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              l10n.rolesTitle,
                              style: textTheme.headlineSmall?.copyWith(
                                fontWeight: FontWeight.w800,
                                color: colors.primaryText,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              l10n.rolesSubtitle,
                              style: textTheme.bodySmall?.copyWith(
                                color: colors.secondaryText,
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (widget.canManage) ...[
                        const SizedBox(width: 10),
                        _CircleButton(
                          icon: Icons.add_rounded,
                          tooltip: l10n.newRole,
                          filled: true,
                          onPressed: widget.onNewRole,
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.screen,
                  ),
                  child: TextField(
                    controller: _search,
                    textInputAction: TextInputAction.search,
                    decoration: InputDecoration(
                      hintText: l10n.searchRolesHint,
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
                Expanded(
                  child: BlocConsumer<RolesCubit, ItemsState<Role>>(
                    listenWhen: (previous, current) =>
                        current is ItemsLoaded<Role> &&
                        current.refreshFailure != null &&
                        (previous is! ItemsLoaded<Role> ||
                            previous.failureTick != current.failureTick),
                    listener: (context, state) {
                      if (state is ItemsLoaded<Role> &&
                          state.refreshFailure != null) {
                        showFailure(context, state.refreshFailure!);
                      }
                    },
                    builder: (context, state) {
                      return switch (state) {
                        ItemsLoading<Role>() => const SingleChildScrollView(
                            child: RowsSkeleton(),
                          ),
                        ItemsFailed<Role>(:final failure) =>
                          SingleChildScrollView(
                            child: ErrorRetryView(
                              failure: failure,
                              onRetry: () => context.read<RolesCubit>().load(),
                            ),
                          ),
                        final ItemsLoaded<Role> loaded => _buildTree(context, loaded),
                      };
                    },
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTree(BuildContext context, ItemsLoaded<Role> state) {
    final l10n = AppLocalizations.of(context)!;
    final query = _search.text;
    final rows = buildRoleRows(
      state.items,
      collapsed: _collapsed,
      query: query,
    );

    return Column(
      children: [
        if (state.isRefreshing) const LinearProgressIndicator(minHeight: 2),
        Expanded(
          child: RefreshIndicator(
            onRefresh: () => context.read<RolesCubit>().refresh(),
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.screen,
                4,
                AppSpacing.screen,
                32,
              ),
              children: [
                RoleRootTile(rolesCount: state.items.length),
                const SizedBox(height: 6),
                if (state.items.isEmpty)
                  EmptyStateView(
                    icon: Icons.account_tree_outlined,
                    message: l10n.rolesEmpty,
                  )
                else if (rows.isEmpty)
                  EmptyStateView(
                    icon: Icons.search_off_rounded,
                    message: l10n.rolesNoResults,
                  )
                else
                  for (final row in rows)
                    RoleTreeTile(
                      key: ValueKey(row.role.id),
                      row: row,
                      onTap: () => widget.onOpenRole(row.role),
                      onToggle: () => _toggle(row.role.id),
                    ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _CircleButton extends StatelessWidget {
  const _CircleButton({
    required this.icon,
    required this.tooltip,
    required this.onPressed,
    this.filled = false,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onPressed;
  final bool filled;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Tooltip(
      message: tooltip,
      child: Material(
        color: filled ? colors.primary : colors.surface,
        shape: CircleBorder(
          side: BorderSide(color: filled ? colors.primary : colors.border),
        ),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: onPressed,
          child: SizedBox(
            width: 46,
            height: 46,
            child: Icon(
              icon,
              size: filled ? 24 : 18,
              color: filled ? colors.onPrimary : colors.primaryText,
            ),
          ),
        ),
      ),
    );
  }
}
