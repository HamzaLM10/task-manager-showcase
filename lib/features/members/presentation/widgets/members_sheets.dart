import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/error/failure_l10n.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/phone/country_dial_codes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_dimens.dart';
import '../../../../core/widgets/phone_input_field.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../roles/domain/entities/role.dart';
import '../../../roles/domain/usecases/roles_use_cases.dart';
import '../../domain/entities/invitation.dart';
import '../../domain/entities/member_filter.dart';
import '../../domain/entities/position.dart';
import '../cubit/invitations_cubit.dart';
import '../cubit/items_state.dart';
import '../cubit/positions_cubit.dart';

const _sheetShape = RoundedRectangleBorder(
  borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.sheet)),
);

Future<T?> _showSheet<T>(BuildContext context, WidgetBuilder builder) {
  return showModalBottomSheet<T>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    backgroundColor: context.colors.background,
    shape: _sheetShape,
    builder: builder,
  );
}

class _SheetTitle extends StatelessWidget {
  const _SheetTitle(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Text(
        text,
        style: Theme.of(context).textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w800,
              color: context.colors.primaryText,
            ),
      ),
    );
  }
}

/// يرفع محتوى الـ sheet فوق الكيبورد ويعطيه الحشوة المعتادة.
class _SheetBody extends StatelessWidget {
  const _SheetBody({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final insets = MediaQuery.of(context).viewInsets.bottom;
    return SafeArea(
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(
          AppSpacing.screen,
          4,
          AppSpacing.screen,
          AppSpacing.screen + insets,
        ),
        child: child,
      ),
    );
  }
}

// الفلتر

Future<MemberFilter?> showMemberFilterSheet(
  BuildContext context, {
  required MemberFilter current,
}) {
  return _showSheet<MemberFilter>(
    context,
    (_) => _FilterBody(current: current),
  );
}

class _FilterBody extends StatefulWidget {
  const _FilterBody({required this.current});

  final MemberFilter current;

  @override
  State<_FilterBody> createState() => _FilterBodyState();
}

class _FilterBodyState extends State<_FilterBody> {
  late String? _role = widget.current.role;
  late bool? _isActive = widget.current.isActive;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final labelStyle = Theme.of(context).textTheme.labelLarge?.copyWith(
          color: context.colors.secondaryText,
          fontWeight: FontWeight.w700,
        );

    return _SheetBody(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          _SheetTitle(l10n.filterTitle),
          Text(l10n.filterRole, style: labelStyle),
          const SizedBox(height: 8),
          _ChoiceWrap<String?>(
            selected: _role,
            onSelected: (value) => setState(() => _role = value),
            options: [
              (value: null, label: l10n.filterAll),
              (value: 'manager', label: l10n.roleManager),
              (value: 'employee', label: l10n.roleEmployee),
            ],
          ),
          const SizedBox(height: 20),
          Text(l10n.filterStatus, style: labelStyle),
          const SizedBox(height: 8),
          _ChoiceWrap<bool?>(
            selected: _isActive,
            onSelected: (value) => setState(() => _isActive = value),
            options: [
              (value: null, label: l10n.filterAll),
              (value: true, label: l10n.statusActive),
              (value: false, label: l10n.statusInactive),
            ],
          ),
          const SizedBox(height: 24),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () => Navigator.of(context).pop(
                    const MemberFilter(),
                  ),
                  child: Text(l10n.resetFilters),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: FilledButton(
                  onPressed: () => Navigator.of(context).pop(
                    MemberFilter(role: _role, isActive: _isActive),
                  ),
                  child: Text(l10n.applyFilters),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ChoiceWrap<T> extends StatelessWidget {
  const _ChoiceWrap({
    required this.options,
    required this.selected,
    required this.onSelected,
  });

  final List<({T value, String label})> options;
  final T selected;
  final ValueChanged<T> onSelected;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final option in options)
          ChoiceChip(
            label: Text(option.label),
            selected: option.value == selected,
            showCheckmark: false,
            selectedColor: colors.accent.withValues(alpha: 0.28),
            backgroundColor: colors.surface,
            side: BorderSide(
              color: option.value == selected ? colors.accent : colors.border,
            ),
            labelStyle: TextStyle(
              color: colors.primaryText,
              fontWeight: option.value == selected
                  ? FontWeight.w800
                  : FontWeight.w500,
            ),
            onSelected: (_) => onSelected(option.value),
          ),
      ],
    );
  }
}

// اختيار المسمى الوظيفي لعضو

Future<({int? positionId})?> showPositionPickerSheet(
  BuildContext context, {
  required List<Position> positions,
  required int? currentId,
}) {
  return _showSheet<({int? positionId})>(
    context,
    (_) => _PickerBody(positions: positions, currentId: currentId),
  );
}

class _PickerBody extends StatelessWidget {
  const _PickerBody({required this.positions, required this.currentId});

  final List<Position> positions;
  final int? currentId;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = context.colors;
    final maxHeight = MediaQuery.of(context).size.height * 0.6;

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.screen),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _SheetTitle(l10n.choosePosition),
            ConstrainedBox(
              constraints: BoxConstraints(maxHeight: maxHeight),
              child: ListView(
                shrinkWrap: true,
                children: [
                  for (final position in positions)
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: Icon(Icons.work_outline_rounded,
                          color: colors.accent),
                      title: Text(position.name),
                      trailing: position.id == currentId
                          ? Icon(Icons.check_circle_rounded,
                              color: colors.success)
                          : null,
                      onTap: () => Navigator.of(context)
                          .pop((positionId: position.id)),
                    ),
                  if (currentId != null)
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading:
                          Icon(Icons.link_off_rounded, color: colors.danger),
                      title: Text(
                        l10n.removePosition,
                        style: TextStyle(color: colors.danger),
                      ),
                      onTap: () =>
                          Navigator.of(context).pop((positionId: null)),
                    ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.card),
          ],
        ),
      ),
    );
  }
}

// إضافة / تعديل مسمى وظيفي

Future<void> showPositionFormSheet(
  BuildContext context, {
  required PositionsCubit cubit,
  Position? existing,
}) {
  return _showSheet<void>(
    context,
    (_) => _PositionForm(cubit: cubit, existing: existing),
  );
}

class _PositionForm extends StatefulWidget {
  const _PositionForm({required this.cubit, this.existing});

  final PositionsCubit cubit;
  final Position? existing;

  @override
  State<_PositionForm> createState() => _PositionFormState();
}

class _PositionFormState extends State<_PositionForm> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _name =
      TextEditingController(text: widget.existing?.name ?? '');
  late bool _active = widget.existing?.isActive ?? true;
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_busy || !(_formKey.currentState?.validate() ?? false)) {
      return;
    }
    final l10n = AppLocalizations.of(context)!;
    final existing = widget.existing;
    final name = _name.text.trim();

    setState(() {
      _busy = true;
      _error = null;
    });

    final failure = existing == null
        ? await widget.cubit.create(name: name, isActive: _active)
        : await widget.cubit.update(existing.id, name: name, isActive: _active);

    if (!mounted) {
      return;
    }
    if (failure != null) {
      setState(() {
        _busy = false;
        _error = failure.localized(l10n);
      });
      return;
    }
    final messenger = ScaffoldMessenger.of(context);
    final message =
        existing == null ? l10n.positionCreated : l10n.changesSaved;
    Navigator.of(context).pop();
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = context.colors;
    final isEdit = widget.existing != null;

    return _SheetBody(
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            _SheetTitle(isEdit ? l10n.editPositionTitle : l10n.newPositionTitle),
            TextFormField(
              controller: _name,
              maxLength: 100,
              autofocus: true,
              textInputAction: TextInputAction.done,
              decoration: InputDecoration(labelText: l10n.positionNameLabel),
              validator: (value) => (value == null || value.trim().isEmpty)
                  ? l10n.fieldRequired
                  : null,
              onFieldSubmitted: (_) => _submit(),
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(l10n.positionActiveLabel),
              value: _active,
              onChanged: _busy ? null : (value) => setState(() => _active = value),
            ),
            if (_error != null) ...[
              const SizedBox(height: 4),
              Text(_error!, style: TextStyle(color: colors.danger)),
            ],
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: _busy ? null : _submit,
                child: _busy
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : Text(l10n.save),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// دعوة عضو

Future<void> showInviteSheet(
  BuildContext context, {
  required InvitationsCubit invitations,
  required PositionsCubit positions,
}) {
  return _showSheet<void>(
    context,
    (_) => _InviteForm(invitations: invitations, positions: positions),
  );
}

class _InviteForm extends StatefulWidget {
  const _InviteForm({required this.invitations, required this.positions});

  final InvitationsCubit invitations;
  final PositionsCubit positions;

  @override
  State<_InviteForm> createState() => _InviteFormState();
}

class _InviteFormState extends State<_InviteForm> {
  static final RegExp _emailPattern = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _phone = TextEditingController();
  InvitationChannel _channel = InvitationChannel.email;
  CountryDialCode _country = defaultCountry;
  int? _positionId;
  final Set<int> _roleIds = {};
  bool _busy = false;
  String? _error;

  // الأدوار: تُجلب من السيرفر عند فتح الورقة.
  List<Role>? _roles;
  Failure? _rolesFailure;
  bool _rolesLoading = true;
  bool _rolesMissing = false;

  @override
  void initState() {
    super.initState();
    _loadRoles();
  }

  @override
  void dispose() {
    _email.dispose();
    _phone.dispose();
    super.dispose();
  }

  Future<void> _loadRoles() async {
    setState(() {
      _rolesLoading = true;
      _rolesFailure = null;
    });
    final result = await getIt<GetRolesUseCase>()();
    if (!mounted) {
      return;
    }
    result.fold(
      (failure) => setState(() {
        _rolesLoading = false;
        _rolesFailure = failure;
      }),
      (roles) => setState(() {
        _rolesLoading = false;
        _roles = roles;
      }),
    );
  }

  String _normalizedPhone() => composePhone(_phone.text, _country);

  Future<void> _submit() async {
    final positionId = _positionId;
    final formOk = _formKey.currentState?.validate() ?? false;
    final noRoles = _roleIds.isEmpty;
    if (noRoles) {
      setState(() => _rolesMissing = true);
    }
    if (_busy || positionId == null || !formOk || noRoles) {
      return;
    }
    final l10n = AppLocalizations.of(context)!;
    final isEmail = _channel == InvitationChannel.email;

    setState(() {
      _busy = true;
      _error = null;
    });

    final failure = await widget.invitations.send(
      channel: _channel,
      email: isEmail ? _email.text.trim() : null,
      phone: isEmail ? null : _normalizedPhone(),
      positionId: positionId,
      roleIds: _roleIds.toList(),
    );

    if (!mounted) {
      return;
    }
    if (failure != null) {
      setState(() {
        _busy = false;
        _error = failure.localized(l10n);
      });
      return;
    }
    final messenger = ScaffoldMessenger.of(context);
    Navigator.of(context).pop();
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(l10n.invitationSent)));
  }

  Widget _channelSwitch(AppLocalizations l10n) {
    return SegmentedButton<InvitationChannel>(
      showSelectedIcon: false,
      segments: [
        ButtonSegment(
          value: InvitationChannel.email,
          icon: const Icon(Icons.mail_outline_rounded, size: 18),
          label: Text(l10n.channelEmail),
        ),
        ButtonSegment(
          value: InvitationChannel.whatsapp,
          icon: const Icon(Icons.chat_outlined, size: 18),
          label: Text(l10n.channelWhatsapp),
        ),
      ],
      selected: {_channel},
      onSelectionChanged: _busy
          ? null
          : (value) => setState(() {
                _channel = value.first;
                _error = null;
              }),
    );
  }

  Widget _rolesSection(AppLocalizations l10n) {
    final colors = context.colors;
    final labelStyle = Theme.of(context).textTheme.labelLarge?.copyWith(
          color: colors.secondaryText,
          fontWeight: FontWeight.w700,
        );

    Widget content;
    if (_rolesLoading) {
      content = const LinearProgressIndicator(minHeight: 3);
    } else if (_rolesFailure != null) {
      content = Row(
        children: [
          Expanded(
            child: Text(
              _rolesFailure!.localized(l10n),
              style: TextStyle(color: colors.danger),
            ),
          ),
          TextButton(onPressed: _loadRoles, child: Text(l10n.retry)),
        ],
      );
    } else if ((_roles ?? const <Role>[]).isEmpty) {
      content = Text(
        l10n.inviteNoRoles,
        style: TextStyle(color: colors.warning),
      );
    } else {
      content = Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          for (final role in _roles!)
            FilterChip(
              label: Text(role.name),
              selected: _roleIds.contains(role.id),
              showCheckmark: false,
              avatar: _roleIds.contains(role.id)
                  ? Icon(Icons.check_rounded, size: 16, color: colors.accent)
                  : null,
              selectedColor: colors.accent.withValues(alpha: 0.28),
              backgroundColor: colors.surface,
              side: BorderSide(
                color:
                    _roleIds.contains(role.id) ? colors.accent : colors.border,
              ),
              labelStyle: TextStyle(
                color: colors.primaryText,
                fontWeight: _roleIds.contains(role.id)
                    ? FontWeight.w800
                    : FontWeight.w500,
              ),
              onSelected: _busy
                  ? null
                  : (_) => setState(() {
                        if (!_roleIds.remove(role.id)) {
                          _roleIds.add(role.id);
                        }
                        _rolesMissing = false;
                      }),
            ),
        ],
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(l10n.inviteRolesLabel, style: labelStyle),
        const SizedBox(height: 4),
        Text(
          l10n.inviteRolesHint,
          style: Theme.of(context)
              .textTheme
              .bodySmall
              ?.copyWith(color: colors.secondaryText),
        ),
        const SizedBox(height: 8),
        content,
        if (_rolesMissing) ...[
          const SizedBox(height: 6),
          Text(
            l10n.inviteRolesRequired,
            style: TextStyle(color: colors.danger, fontSize: 12),
          ),
        ],
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = context.colors;
    final isEmail = _channel == InvitationChannel.email;

    return _SheetBody(
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            _SheetTitle(l10n.inviteMemberTitle),
            Text(
              isEmail ? l10n.inviteMemberHint : l10n.inviteMemberHintWhatsapp,
              style: Theme.of(context)
                  .textTheme
                  .bodyMedium
                  ?.copyWith(color: colors.secondaryText),
            ),
            const SizedBox(height: 16),
            SizedBox(width: double.infinity, child: _channelSwitch(l10n)),
            const SizedBox(height: 12),
            if (isEmail)
              TextFormField(
                controller: _email,
                keyboardType: TextInputType.emailAddress,
                textDirection: TextDirection.ltr,
                autofillHints: const [AutofillHints.email],
                decoration: InputDecoration(labelText: l10n.emailAddress),
                validator: (value) {
                  final text = value?.trim() ?? '';
                  if (text.isEmpty) {
                    return l10n.fieldRequired;
                  }
                  return _emailPattern.hasMatch(text) ? null : l10n.invalidEmail;
                },
              )
            else
              FormField<String>(
                validator: (_) {
                  if (_phone.text.trim().isEmpty) {
                    return l10n.fieldRequired;
                  }
                  return isValidPhone(_normalizedPhone())
                      ? null
                      : l10n.invalidPhone;
                },
                builder: (field) => Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    PhoneInputField(
                      controller: _phone,
                      country: _country,
                      enabled: !_busy,
                      onCountryChanged: (value) => setState(() {
                        _country = value;
                        field.reset();
                      }),
                    ),
                    if (field.hasError)
                      Padding(
                        padding: const EdgeInsetsDirectional.only(
                          start: 16,
                          top: 6,
                        ),
                        child: Text(
                          field.errorText!,
                          style: TextStyle(color: colors.danger, fontSize: 12),
                        ),
                      ),
                  ],
                ),
              ),
            const SizedBox(height: 12),
            BlocBuilder<PositionsCubit, ItemsState<Position>>(
              bloc: widget.positions,
              builder: (context, state) {
                final active = state is ItemsLoaded<Position>
                    ? state.items.where((p) => p.isActive).toList()
                    : <Position>[];
                if (state is ItemsLoaded<Position> && active.isEmpty) {
                  return Text(
                    l10n.noActivePositions,
                    style: TextStyle(color: colors.warning),
                  );
                }
                if (state is! ItemsLoaded<Position>) {
                  return const LinearProgressIndicator(minHeight: 3);
                }
                return DropdownButtonFormField<int>(
                  initialValue: active.any((p) => p.id == _positionId)
                      ? _positionId
                      : null,
                  isExpanded: true,
                  decoration: InputDecoration(labelText: l10n.positionFieldLabel),
                  items: [
                    for (final position in active)
                      DropdownMenuItem(
                        value: position.id,
                        child: Text(position.name),
                      ),
                  ],
                  validator: (value) => value == null ? l10n.fieldRequired : null,
                  onChanged: _busy
                      ? null
                      : (value) => setState(() => _positionId = value),
                );
              },
            ),
            const SizedBox(height: 16),
            _rolesSection(l10n),
            if (_error != null) ...[
              const SizedBox(height: 12),
              Text(_error!, style: TextStyle(color: colors.danger)),
            ],
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: _busy ? null : _submit,
                icon: _busy
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.send_rounded),
                label: Text(l10n.sendInvitation),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
