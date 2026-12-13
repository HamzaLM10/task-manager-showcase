import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_dimens.dart';
import '../../../../core/widgets/app_feedback.dart';
import '../../../../core/widgets/home_waves_painter.dart';
import '../../../../core/widgets/state_views.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../projects/presentation/widgets/project_form_section.dart';
import '../../domain/entities/permission_catalog.dart';
import '../../domain/entities/role.dart';
import '../../domain/entities/role_tree.dart';
import '../cubit/role_form_cubit.dart';
import '../widgets/role_parent_picker.dart';
import '../widgets/role_permissions_picker.dart';
import '../widgets/role_visuals.dart';

/// وسائط صفحة النموذج: [role] غير null = تعديل، و[parentId] لإنشاء دور
/// فرعي تحت دور معيّن.
class RoleFormArgs {
  const RoleFormArgs({this.role, this.parentId});

  final Role? role;
  final int? parentId;
}

/// نموذج دور (إنشاء/تعديل) في صفحة واحدة بأربع خطوات مرقّمة. تُغلق بـ
/// pop(Role) عند نجاح الحفظ.
class RoleFormPage extends StatelessWidget {
  const RoleFormPage({super.key, required this.args});

  final RoleFormArgs args;

  @override
  Widget build(BuildContext context) {
    return BlocProvider<RoleFormCubit>(
      create: (_) => getIt<RoleFormCubit>()..load(),
      child: _FormView(args: args),
    );
  }
}

class _FormView extends StatefulWidget {
  const _FormView({required this.args});

  final RoleFormArgs args;

  @override
  State<_FormView> createState() => _FormViewState();
}

class _FormViewState extends State<_FormView> {
  final _formKey = GlobalKey<FormState>();
  final List<GlobalKey> _stepKeys = List.generate(4, (_) => GlobalKey());
  late final TextEditingController _name;
  late final TextEditingController _description;
  late int? _parentId;
  late Set<String> _selected;
  late final String _initialSignature;
  bool _allowPop = false;

  Role? get _role => widget.args.role;
  bool get _isEdit => _role != null;

  @override
  void initState() {
    super.initState();
    final role = _role;
    _name = TextEditingController(text: role?.name ?? '');
    _description = TextEditingController(text: role?.description ?? '');
    _parentId = role != null ? role.parentId : widget.args.parentId;
    _selected = {...?role?.permissions};
    _initialSignature = _signature();
    _name.addListener(_rebuild);
    _description.addListener(_rebuild);
  }

  @override
  void dispose() {
    _name.dispose();
    _description.dispose();
    super.dispose();
  }

  void _rebuild() => setState(() {});

  String _signature() => [
        _name.text.trim(),
        _description.text.trim(),
        _parentId,
        (_selected.toList()..sort()).join(','),
      ].join('|');

  bool get _dirty => _signature() != _initialSignature;

  void _scrollTo(int step) {
    final context = _stepKeys[step].currentContext;
    if (context != null) {
      Scrollable.ensureVisible(
        context,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
        alignment: 0.02,
      );
    }
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) {
      _scrollTo(0);
      return;
    }
    final l10n = AppLocalizations.of(context)!;
    final cubit = context.read<RoleFormCubit>();
    final draft = RoleDraft(
      name: _name.text.trim(),
      description: _description.text.trim(),
      parentId: _parentId,
      permissions: _selected.toList(),
    );
    final result = await cubit.submit(draft, roleId: _role?.id);
    if (!mounted) {
      return;
    }
    result.fold(
      (failure) => showFailure(context, failure),
      (saved) {
        showMessage(context, _isEdit ? l10n.roleUpdated : l10n.roleCreated);
        setState(() => _allowPop = true);
        context.pop(saved);
      },
    );
  }

  Future<void> _onBack() async {
    final l10n = AppLocalizations.of(context)!;
    if (!_dirty) {
      setState(() => _allowPop = true);
      context.pop();
      return;
    }
    final discard = await confirmDialog(
      context,
      title: l10n.projectDiscardTitle,
      body: l10n.projectDiscardBody,
      confirmLabel: l10n.projectDiscardConfirm,
      destructive: true,
    );
    if (discard && mounted) {
      setState(() => _allowPop = true);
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
    final state = context.watch<RoleFormCubit>().state;

    final nameDone = _name.text.trim().isNotEmpty;
    final permsDone = _selected.isNotEmpty;

    return PopScope(
      canPop: _allowPop,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) {
          _onBack();
        }
      },
      child: Scaffold(
        body: Stack(
          children: [
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              height: 220,
              child: IgnorePointer(
                child: CustomPaint(
                  painter: HomeWavesPainter(
                    primaryColor: colors.accent
                        .withValues(alpha: isDark ? 0.10 : 0.22),
                    secondaryColor: colors.surfaceElevated
                        .withValues(alpha: isDark ? 0.35 : 0.40),
                    mirror: !isRtl,
                  ),
                ),
              ),
            ),
            SafeArea(
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(8, 4, 16, 0),
                    child: Row(
                      children: [
                        IconButton(
                          onPressed: state.isSubmitting ? null : _onBack,
                          icon: const Icon(Icons.close_rounded),
                        ),
                        Expanded(
                          child: Text(
                            _isEdit
                                ? l10n.roleFormEditTitle
                                : l10n.roleFormNewTitle,
                            style: textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.w800,
                              color: colors.primaryText,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.screen,
                      8,
                      AppSpacing.screen,
                      0,
                    ),
                    child: _StepBar(
                      labels: [
                        l10n.roleStepInfo,
                        l10n.roleStepPlace,
                        l10n.roleStepPermissions,
                        l10n.roleStepReview,
                      ],
                      done: [
                        nameDone,
                        true,
                        permsDone,
                        nameDone && permsDone,
                      ],
                      onTap: _scrollTo,
                    ),
                  ),
                  Expanded(child: _body(context, state)),
                ],
              ),
            ),
          ],
        ),
        bottomNavigationBar: SafeArea(
          child: Container(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.screen,
              10,
              AppSpacing.screen,
              12,
            ),
            decoration: BoxDecoration(
              color: colors.background,
              border: Border(top: BorderSide(color: colors.divider)),
            ),
            child: SizedBox(
              height: 52,
              child: FilledButton.icon(
                onPressed: state.isSubmitting || state.catalog == null
                    ? null
                    : _submit,
                icon: state.isSubmitting
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2.5),
                      )
                    : const Icon(Icons.check_rounded),
                label: Text(
                  _isEdit ? l10n.roleFormSave : l10n.roleFormCreate,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _body(BuildContext context, RoleFormState state) {
    final l10n = AppLocalizations.of(context)!;
    final catalog = state.catalog;

    if (state.loading && catalog == null) {
      return const SingleChildScrollView(
        padding: EdgeInsets.only(top: 12),
        child: RowsSkeleton(),
      );
    }
    final failure = state.failure;
    if (catalog == null) {
      return SingleChildScrollView(
        child: ErrorRetryView(
          failure: failure ?? const UnknownFailure(),
          onRetry: () => context.read<RoleFormCubit>().load(),
        ),
      );
    }

    final role = _role;
    final blocked = <int>{
      if (role != null) role.id,
      if (role != null) ...descendantIds(state.roles, role.id),
    };
    final allowedParents = [
      for (final r in state.roles)
        if (!blocked.contains(r.id)) r,
    ];
    // الأب الحالي يجب أن يبقى ضمن الخيارات؛ وإلا نعيده للشركة.
    if (_parentId != null && blocked.contains(_parentId)) {
      _parentId = null;
    }

    return Form(
      key: _formKey,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.screen,
          14,
          AppSpacing.screen,
          24,
        ),
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        children: [
          KeyedSubtree(
            key: _stepKeys[0],
            child: ProjectFormSection(
              step: 1,
              title: l10n.roleStepInfo,
              child: Column(
                children: [
                  TextFormField(
                    controller: _name,
                    maxLength: 100,
                    textInputAction: TextInputAction.next,
                    decoration: InputDecoration(
                      labelText: l10n.roleNameLabel,
                      hintText: l10n.roleNameHint,
                      prefixIcon: const Icon(Icons.shield_outlined),
                    ),
                    validator: (value) {
                      final text = value?.trim() ?? '';
                      if (text.isEmpty) {
                        return l10n.roleNameRequired;
                      }
                      if (text.length > 100) {
                        return l10n.roleNameTooLong;
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 8),
                  TextFormField(
                    controller: _description,
                    maxLength: 500,
                    minLines: 3,
                    maxLines: 6,
                    textCapitalization: TextCapitalization.sentences,
                    decoration: InputDecoration(
                      labelText: l10n.roleDescriptionLabel,
                      hintText: l10n.roleDescriptionHint,
                      alignLabelWithHint: true,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.card),
          KeyedSubtree(
            key: _stepKeys[1],
            child: ProjectFormSection(
              step: 2,
              title: l10n.rolePickParent,
              child: RoleParentPicker(
                roles: allowedParents,
                allRoles: state.roles,
                value: _parentId,
                newRoleName: _name.text,
                onChanged: (id) => setState(() => _parentId = id),
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.card),
          KeyedSubtree(
            key: _stepKeys[2],
            child: ProjectFormSection(
              step: 3,
              title: l10n.roleStepPermissions,
              child: RolePermissionsPicker(
                catalog: catalog,
                selected: _selected,
                onChanged: (next) => setState(() => _selected = next),
                onNotice: (message) => showMessage(context, message),
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.card),
          KeyedSubtree(
            key: _stepKeys[3],
            child: ProjectFormSection(
              step: 4,
              title: l10n.roleStepReview,
              child: _Review(
                name: _name.text.trim(),
                description: _description.text.trim(),
                parentName: _parentName(state.roles),
                catalog: catalog,
                selected: _selected,
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _parentName(List<Role> roles) {
    for (final r in roles) {
      if (r.id == _parentId) {
        return r.name;
      }
    }
    return AppLocalizations.of(context)!.rolesCompany;
  }
}

/// شريط الخطوات الأربع: دائرة برقم أو علامة ✓ عند الاكتمال، والضغط ينقل
/// لقسم الخطوة.
class _StepBar extends StatelessWidget {
  const _StepBar({
    required this.labels,
    required this.done,
    required this.onTap,
  });

  final List<String> labels;
  final List<bool> done;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final textTheme = Theme.of(context).textTheme;

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(AppRadius.card),
        border: Border.all(color: colors.border),
      ),
      child: Row(
        children: [
          for (var i = 0; i < labels.length; i++)
            Expanded(
              child: InkWell(
                borderRadius: BorderRadius.circular(AppRadius.small),
                onTap: () => onTap(i),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 26,
                        height: 26,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: done[i]
                              ? colors.success
                              : colors.surfaceElevated.withValues(alpha: 0.6),
                        ),
                        child: done[i]
                            ? const Icon(
                                Icons.check_rounded,
                                size: 16,
                                color: Colors.white,
                              )
                            : Text(
                                '${i + 1}',
                                style: textTheme.labelMedium?.copyWith(
                                  fontWeight: FontWeight.w800,
                                  color: colors.primaryText,
                                ),
                              ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        labels[i],
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: textTheme.labelSmall?.copyWith(
                          color: colors.primaryText,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// ملخص قبل الحفظ: الاسم والوصف والموقع وعدد الصلاحيات مجمّعة حسب الميزة.
class _Review extends StatelessWidget {
  const _Review({
    required this.name,
    required this.description,
    required this.parentName,
    required this.catalog,
    required this.selected,
  });

  final String name;
  final String description;
  final String parentName;
  final PermissionCatalog catalog;
  final Set<String> selected;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = context.colors;
    final textTheme = Theme.of(context).textTheme;

    final groups = <({PermissionGroup group, List<PermissionItem> items})>[];
    final known = <String>{};
    for (final group in catalog.groups) {
      final items = [
        for (final item in group.permissions)
          if (selected.contains(item.code)) item,
      ];
      known.addAll(items.map((i) => i.code));
      if (items.isNotEmpty) {
        groups.add((group: group, items: items));
      }
    }
    final unknown = [
      for (final code in selected)
        if (!known.contains(code)) code,
    ];

    Widget row(String label, String value) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: 96,
              child: Text(
                label,
                style: textTheme.labelMedium?.copyWith(
                  color: colors.secondaryText,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            Expanded(
              child: Text(
                value,
                style: textTheme.bodyMedium?.copyWith(
                  color: colors.primaryText,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        row(
          l10n.roleNameLabel,
          name.isEmpty ? '—' : name,
        ),
        row(
          l10n.roleDescriptionLabel,
          description.isEmpty ? l10n.roleNoDescription : description,
        ),
        row(l10n.roleParentLabel, parentName),
        row(
          l10n.roleStepPermissions,
          l10n.rolePermissionsCount(selected.length),
        ),
        const SizedBox(height: 10),
        if (selected.isEmpty)
          Text(
            l10n.rolePermissionsNone,
            style: textTheme.bodyMedium?.copyWith(color: colors.warning),
          )
        else ...[
          Text(
            l10n.roleReviewGroups,
            style: textTheme.labelLarge?.copyWith(
              fontWeight: FontWeight.w800,
              color: colors.primaryText,
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final entry in groups)
                Chip(
                  avatar: Icon(
                    featureIcon(entry.group.feature),
                    size: 16,
                    color: colors.primary,
                  ),
                  label: Text(
                    '${groupLabel(l10n, entry.group)} (${entry.items.length})',
                  ),
                ),
              if (unknown.isNotEmpty) Chip(label: Text('… (${unknown.length})')),
            ],
          ),
        ],
      ],
    );
  }
}
