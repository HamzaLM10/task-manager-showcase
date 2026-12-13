import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_dimens.dart';
import '../../../../core/widgets/action_buttons.dart';
import '../../../../core/widgets/member_avatar.dart';
import '../../../../core/widgets/state_views.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/ticket_filter.dart';
import '../../domain/entities/ticket_request.dart';
import '../cubit/assignable_members_cubit.dart';
import 'ticket_buttons.dart';

const _sheetShape = RoundedRectangleBorder(
  borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.sheet)),
);

Future<T?> _showSheet<T>(BuildContext context, WidgetBuilder builder) {
  return showModalBottomSheet<T>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    useSafeArea: true,
    backgroundColor: context.colors.background,
    shape: _sheetShape,
    builder: builder,
  );
}

InputDecoration _fieldDecoration(
  BuildContext context, {
  required String hint,
  IconData? icon,
}) {
  final colors = context.colors;
  OutlineInputBorder border(Color color) => OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppRadius.input),
        borderSide: BorderSide(color: color),
      );
  return InputDecoration(
    hintText: hint,
    prefixIcon: icon == null
        ? null
        : Icon(icon, color: colors.secondaryText),
    filled: true,
    fillColor: colors.inputBackground,
    isDense: true,
    contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
    enabledBorder: border(colors.inputBorder),
    focusedBorder: border(colors.accent),
    border: border(colors.inputBorder),
  );
}

/// شخص قابل للاختيار في الورقتين (فلتر الموظف وإسناد الطلب).
class _Pick {
  const _Pick({
    required this.id,
    required this.name,
    this.avatarUrl,
    this.subtitle,
  });

  final int id;
  final String name;
  final String? avatarUrl;
  final String? subtitle;
}

/// صف اختيار مخصّص (بلا ListTile حتى لا تظهر تحذيرات الحبر داخل الأوراق).
class _PickRow extends StatelessWidget {
  const _PickRow({
    required this.title,
    required this.selected,
    required this.onTap,
    this.subtitle,
    this.leading,
  });

  final String title;
  final String? subtitle;
  final Widget? leading;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final textTheme = Theme.of(context).textTheme;
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(16),
    );

    return Material(
      color: selected ? colors.accent.withValues(alpha: 0.14) : Colors.transparent,
      shape: shape,
      child: InkWell(
        customBorder: shape,
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
          child: Row(
            children: [
              if (leading != null) ...[leading!, const SizedBox(width: 12)],
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: colors.primaryText,
                      ),
                    ),
                    if (subtitle != null && subtitle!.isNotEmpty)
                      Text(
                        subtitle!,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: textTheme.bodySmall?.copyWith(
                          color: colors.secondaryText,
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              AnimatedContainer(
                duration: const Duration(milliseconds: 150),
                width: 26,
                height: 26,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: selected ? colors.primary : Colors.transparent,
                  border: Border.all(
                    color: selected ? colors.primary : colors.border,
                    width: 1.6,
                  ),
                ),
                child: selected
                    ? Icon(Icons.check_rounded, size: 16, color: colors.onPrimary)
                    : null,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// شريحة خيار (للمصدر في الفلتر).
class _OptionChip extends StatelessWidget {
  const _OptionChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final shape = StadiumBorder(
      side: BorderSide(color: selected ? colors.accent : colors.border),
    );
    return Material(
      color: selected ? colors.primary : colors.surface,
      shape: shape,
      child: InkWell(
        customBorder: shape,
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          child: Text(
            label,
            style: Theme.of(context).textTheme.labelLarge?.copyWith(
                  color: selected ? colors.onPrimary : colors.primaryText,
                  fontWeight: FontWeight.w700,
                ),
          ),
        ),
      ),
    );
  }
}

List<_Pick> _picksFrom(AssignableMembersState state) {
  return [
    for (final member in state.members)
      _Pick(
        id: member.id,
        name: member.name,
        avatarUrl: member.avatarUrl,
        subtitle: member.position?.name,
      ),
  ];
}

bool _matches(_Pick pick, String query) {
  final needle = query.trim().toLowerCase();
  return needle.isEmpty ||
      pick.name.toLowerCase().contains(needle) ||
      (pick.subtitle ?? '').toLowerCase().contains(needle);
}

// ───────────────────────── فلتر الطلبات ─────────────────────────

/// ورقة تصفية الطلبات (مصدر الطلبات + موظف محدد). تعيد الفلتر الجديد أو null
/// عند الإغلاق دون تطبيق.
Future<TicketFilter?> showTicketFilterSheet(
  BuildContext context, {
  required TicketFilter current,
}) {
  return _showSheet<TicketFilter>(
    context,
    (_) => BlocProvider<AssignableMembersCubit>(
      create: (_) => getIt<AssignableMembersCubit>()..load(),
      child: _FilterBody(current: current),
    ),
  );
}

class _FilterBody extends StatefulWidget {
  const _FilterBody({required this.current});

  final TicketFilter current;

  @override
  State<_FilterBody> createState() => _FilterBodyState();
}

class _FilterBodyState extends State<_FilterBody> {
  final TextEditingController _search = TextEditingController();
  late TicketScope _scope = widget.current.scope;
  late int? _userId = widget.current.userId;
  late String? _userName = widget.current.userName;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  String _scopeLabel(AppLocalizations l10n, TicketScope scope) {
    return switch (scope) {
      TicketScope.all => l10n.ticketScopeAll,
      TicketScope.created => l10n.ticketScopeCreated,
      TicketScope.assigned => l10n.ticketScopeAssigned,
    };
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = context.colors;
    final textTheme = Theme.of(context).textTheme;
    final state = context.watch<AssignableMembersCubit>().state;
    final picks = [
      for (final pick in _picksFrom(state))
        if (_matches(pick, _search.text)) pick,
    ];

    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.screen),
              child: Text(
                l10n.ticketFilterTitle,
                style: textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w800,
                  color: colors.primaryText,
                ),
              ),
            ),
            const SizedBox(height: 16),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.screen),
              child: Text(
                l10n.ticketFilterScope,
                style: textTheme.labelLarge?.copyWith(
                  color: colors.secondaryText,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            const SizedBox(height: 8),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.screen),
              child: Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final scope in TicketScope.values)
                    _OptionChip(
                      label: _scopeLabel(l10n, scope),
                      selected: _scope == scope,
                      onTap: () => setState(() => _scope = scope),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.screen),
              child: Text(
                l10n.ticketFilterEmployee,
                style: textTheme.labelLarge?.copyWith(
                  color: colors.secondaryText,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            const SizedBox(height: 8),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.screen),
              child: TextField(
                controller: _search,
                onChanged: (_) => setState(() {}),
                decoration: _fieldDecoration(
                  context,
                  hint: l10n.ticketSearchEmployeesHint,
                  icon: Icons.search_rounded,
                ),
              ),
            ),
            const SizedBox(height: 8),
            ConstrainedBox(
              constraints: BoxConstraints(
                maxHeight: MediaQuery.sizeOf(context).height * 0.32,
              ),
              child: state.isLoading
                  ? const Padding(
                      padding: EdgeInsets.symmetric(vertical: 24),
                      child: Center(child: CircularProgressIndicator()),
                    )
                  : state.failure != null
                      ? ErrorRetryView(
                          failure: state.failure!,
                          onRetry: context.read<AssignableMembersCubit>().load,
                        )
                      : ListView(
                          shrinkWrap: true,
                          padding: const EdgeInsets.symmetric(horizontal: 10),
                          children: [
                            _PickRow(
                              title: l10n.ticketFilterAllEmployees,
                              selected: _userId == null,
                              onTap: () => setState(() {
                                _userId = null;
                                _userName = null;
                              }),
                            ),
                            for (final pick in picks)
                              _PickRow(
                                title: pick.name,
                                subtitle: pick.subtitle,
                                leading: MemberAvatar(
                                  name: pick.name,
                                  url: pick.avatarUrl,
                                  size: 34,
                                ),
                                selected: _userId == pick.id,
                                onTap: () => setState(() {
                                  _userId = pick.id;
                                  _userName = pick.name;
                                }),
                              ),
                          ],
                        ),
            ),
            const SizedBox(height: 14),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.screen),
              child: Row(
                children: [
                  Expanded(
                    child: OutlinedActionButton(
                      label: l10n.resetFilters,
                      icon: Icons.restart_alt_rounded,
                      onPressed: () => Navigator.of(context).pop(
                        const TicketFilter(),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: GradientActionButton(
                      label: l10n.applyFilters,
                      icon: Icons.check_rounded,
                      onPressed: () => Navigator.of(context).pop(
                        TicketFilter(
                          scope: _scope,
                          userId: _userId,
                          userName: _userName,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }
}

// ───────────────────────── رفض الطلب ─────────────────────────

/// ورقة رفض: السبب إجباري (كما في الموقع). تعيد نصه أو null عند الإلغاء.
Future<String?> showRejectTicketSheet(
  BuildContext context, {
  required TicketRequest ticket,
}) {
  return _showSheet<String>(context, (_) => _RejectBody(ticket: ticket));
}

class _RejectBody extends StatefulWidget {
  const _RejectBody({required this.ticket});

  final TicketRequest ticket;

  @override
  State<_RejectBody> createState() => _RejectBodyState();
}

class _RejectBodyState extends State<_RejectBody> {
  final TextEditingController _reason = TextEditingController();

  @override
  void dispose() {
    _reason.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = context.colors;
    final textTheme = Theme.of(context).textTheme;

    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.screen,
            0,
            AppSpacing.screen,
            16,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 46,
                    height: 46,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: colors.danger.withValues(alpha: 0.14),
                    ),
                    child: Icon(Icons.close_rounded, color: colors.danger),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      l10n.ticketRejectTitle,
                      style: textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w800,
                        color: colors.primaryText,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                widget.ticket.title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: textTheme.bodyMedium?.copyWith(
                  color: colors.secondaryText,
                ),
              ),
              const SizedBox(height: 14),
              TextField(
                controller: _reason,
                minLines: 3,
                maxLines: 5,
                maxLength: 1000,
                onChanged: (_) => setState(() {}),
                textInputAction: TextInputAction.newline,
                decoration: _fieldDecoration(
                  context,
                  hint: l10n.ticketRejectHint,
                ),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: TicketButton(
                      label: l10n.cancel,
                      icon: Icons.close_rounded,
                      tone: TicketButtonTone.soft,
                      height: 46,
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TicketButton(
                      label: l10n.ticketReject,
                      icon: Icons.block_rounded,
                      tone: TicketButtonTone.danger,
                      filled: true,
                      height: 46,
                      // السبب إجباري كما في الموقع.
                      onPressed: _reason.text.trim().isEmpty
                          ? null
                          : () => Navigator.of(context).pop(_reason.text.trim()),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ───────────────────────── إسناد الطلب ─────────────────────────

class TicketAssignInput {
  const TicketAssignInput({required this.ids, this.note});

  final List<int> ids;
  final String? note;
}

/// ورقة إسناد الطلب: اختيار متعدد من الموظفين النشطين (واحد على الأقل)
/// وملاحظة اختيارية. تعيد المدخلات أو null عند الإلغاء.
Future<TicketAssignInput?> showAssignTicketSheet(
  BuildContext context, {
  required TicketRequest ticket,
}) {
  return _showSheet<TicketAssignInput>(
    context,
    (_) => BlocProvider<AssignableMembersCubit>(
      create: (_) => getIt<AssignableMembersCubit>()..load(),
      child: _AssignBody(ticket: ticket),
    ),
  );
}

class _AssignBody extends StatefulWidget {
  const _AssignBody({required this.ticket});

  final TicketRequest ticket;

  @override
  State<_AssignBody> createState() => _AssignBodyState();
}

class _AssignBodyState extends State<_AssignBody> {
  final TextEditingController _search = TextEditingController();
  late final TextEditingController _note = TextEditingController(
    text: widget.ticket.assignmentNote ?? '',
  );
  late final List<int> _selected = [
    for (final assignee in widget.ticket.assignees) assignee.person.id,
  ];

  @override
  void dispose() {
    _search.dispose();
    _note.dispose();
    super.dispose();
  }

  void _toggle(int id) {
    setState(() {
      if (!_selected.remove(id)) {
        _selected.add(id);
      }
    });
  }

  /// الأعضاء النشطون، ويُضاف إليهم من أُسند إليهم سابقاً ولم يعودوا فيها
  /// (مثلاً عضو عُطّل) كي لا يُحذفوا دون قصد.
  List<_Pick> _all(AssignableMembersState state) {
    final picks = _picksFrom(state);
    for (final assignee in widget.ticket.assignees.reversed) {
      if (!picks.any((pick) => pick.id == assignee.person.id)) {
        picks.insert(
          0,
          _Pick(
            id: assignee.person.id,
            name: assignee.person.name,
            avatarUrl: assignee.person.avatarUrl,
            subtitle: assignee.person.positionName,
          ),
        );
      }
    }
    return picks;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = context.colors;
    final textTheme = Theme.of(context).textTheme;
    final state = context.watch<AssignableMembersCubit>().state;
    final picks = [
      for (final pick in _all(state))
        if (_matches(pick, _search.text)) pick,
    ];

    return SizedBox(
      height: MediaQuery.sizeOf(context).height * 0.82,
      child: Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.screen),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      l10n.ticketAssignTitle,
                      style: textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w800,
                        color: colors.primaryText,
                      ),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: colors.accent.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Text(
                      l10n.ticketAssignSelected(_selected.length),
                      style: textTheme.labelMedium?.copyWith(
                        color: colors.primaryText,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.screen,
                6,
                AppSpacing.screen,
                12,
              ),
              child: Align(
                alignment: AlignmentDirectional.centerStart,
                child: Text(
                  l10n.ticketAssignHint,
                  style: textTheme.bodySmall?.copyWith(
                    color: colors.secondaryText,
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.screen),
              child: TextField(
                controller: _search,
                onChanged: (_) => setState(() {}),
                decoration: _fieldDecoration(
                  context,
                  hint: l10n.ticketSearchEmployeesHint,
                  icon: Icons.search_rounded,
                ),
              ),
            ),
            const SizedBox(height: 6),
            Expanded(
              child: state.isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : state.failure != null && picks.isEmpty
                      ? ListView(
                          children: [
                            ErrorRetryView(
                              failure: state.failure!,
                              onRetry:
                                  context.read<AssignableMembersCubit>().load,
                            ),
                          ],
                        )
                      : picks.isEmpty
                          ? EmptyStateView(
                              icon: Icons.group_off_rounded,
                              message: l10n.ticketNoEmployees,
                            )
                          : ListView.builder(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                              ),
                              itemCount: picks.length,
                              itemBuilder: (context, index) {
                                final pick = picks[index];
                                return _PickRow(
                                  title: pick.name,
                                  subtitle: pick.subtitle,
                                  leading: MemberAvatar(
                                    name: pick.name,
                                    url: pick.avatarUrl,
                                    size: 34,
                                  ),
                                  selected: _selected.contains(pick.id),
                                  onTap: () => _toggle(pick.id),
                                );
                              },
                            ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.screen,
                8,
                AppSpacing.screen,
                0,
              ),
              child: TextField(
                controller: _note,
                minLines: 1,
                maxLines: 2,
                maxLength: 1000,
                decoration: _fieldDecoration(
                  context,
                  hint: l10n.ticketAssignNoteHint,
                ),
              ),
            ),
            SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.screen,
                  4,
                  AppSpacing.screen,
                  12,
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: TicketButton(
                        label: l10n.ticketAssignConfirm,
                        icon: Icons.person_add_alt_1_rounded,
                        filled: true,
                        height: 48,
                        onPressed: _selected.isEmpty
                            ? null
                            : () => Navigator.of(context).pop(
                                  TicketAssignInput(
                                    ids: List<int>.of(_selected),
                                    note: _note.text.trim(),
                                  ),
                                ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
