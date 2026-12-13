import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_dimens.dart';
import '../../../../core/widgets/app_feedback.dart';
import '../../../../core/widgets/home_waves_painter.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../projects/domain/entities/project.dart';
import '../../../projects/presentation/widgets/project_form_section.dart';
import '../../../projects/presentation/widgets/project_form_team.dart';
import '../../domain/entities/announcement.dart';
import '../cubit/announcement_form_cubit.dart';
import '../widgets/announcement_card.dart';

/// وسائط النموذج: [announcement] غير null = تعديل (عنوان ونص فقط).
class AnnouncementFormArgs {
  const AnnouncementFormArgs({this.announcement});

  final Announcement? announcement;
}

/// نموذج نشر/تعديل تعميم: صفحة كاملة على الـ root navigator. تُغلق بـ
/// pop(Announcement) عند نجاح الحفظ.
class AnnouncementFormPage extends StatelessWidget {
  const AnnouncementFormPage({super.key, required this.args});

  final AnnouncementFormArgs args;

  @override
  Widget build(BuildContext context) {
    return BlocProvider<AnnouncementFormCubit>(
      create: (_) {
        final cubit = getIt<AnnouncementFormCubit>();
        // الأعضاء يلزمون عند النشر فقط (اختيار موظفين محددين).
        if (args.announcement == null) {
          cubit.loadMembers();
        }
        return cubit;
      },
      child: _FormView(args: args),
    );
  }
}

class _FormView extends StatefulWidget {
  const _FormView({required this.args});

  final AnnouncementFormArgs args;

  @override
  State<_FormView> createState() => _FormViewState();
}

class _FormViewState extends State<_FormView> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _title;
  late final TextEditingController _body;
  late AnnouncementAudience _audience;
  List<ProjectPerson> _team = const [];
  late final String _initialSignature;
  bool _showTeamError = false;
  bool _allowPop = false;

  Announcement? get _existing => widget.args.announcement;
  bool get _isEdit => _existing != null;

  @override
  void initState() {
    super.initState();
    final existing = _existing;
    _title = TextEditingController(text: existing?.title ?? '');
    _body = TextEditingController(text: existing?.body ?? '');
    _audience = existing?.audience ?? AnnouncementAudience.allEmployees;
    _initialSignature = _signature();
    _title.addListener(_rebuild);
    _body.addListener(_rebuild);
  }

  @override
  void dispose() {
    _title.dispose();
    _body.dispose();
    super.dispose();
  }

  void _rebuild() => setState(() {});

  String _signature() => [
        _title.text.trim(),
        _body.text.trim(),
        _audience.apiValue,
        (_team.map((p) => p.id).toList()..sort()).join(','),
      ].join('|');

  bool get _dirty => _signature() != _initialSignature;

  Future<void> _submit() async {
    final l10n = AppLocalizations.of(context)!;
    final formOk = _formKey.currentState?.validate() ?? false;
    final needsTeam = !_isEdit &&
        _audience == AnnouncementAudience.selectedEmployees &&
        _team.isEmpty;
    if (needsTeam) {
      setState(() => _showTeamError = true);
    }
    if (!formOk || needsTeam) {
      return;
    }

    final cubit = context.read<AnnouncementFormCubit>();
    final title = _title.text.trim();
    final body = _body.text.trim();
    final existing = _existing;
    final result = existing == null
        ? await cubit.publish(
            AnnouncementDraft(
              title: title,
              body: body,
              audience: _audience,
              employeeIds: [for (final p in _team) p.id],
            ),
          )
        : await cubit.update(existing.id, title: title, body: body);
    if (!mounted) {
      return;
    }
    result.fold(
      (failure) => showFailure(context, failure),
      (saved) {
        showMessage(
          context,
          _isEdit ? l10n.announcementUpdated : l10n.announcementPublished,
        );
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
    final state = context.watch<AnnouncementFormCubit>().state;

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
                                ? l10n.announcementFormEditTitle
                                : l10n.announcementFormNewTitle,
                            style: textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.w800,
                              color: colors.primaryText,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: Form(
                      key: _formKey,
                      child: ListView(
                        padding: const EdgeInsets.fromLTRB(
                          AppSpacing.screen,
                          12,
                          AppSpacing.screen,
                          24,
                        ),
                        keyboardDismissBehavior:
                            ScrollViewKeyboardDismissBehavior.onDrag,
                        children: [
                          _preview(context, state),
                          const SizedBox(height: AppSpacing.card),
                          ProjectFormSection(
                            step: 1,
                            title: l10n.announcementStepContent,
                            child: Column(
                              children: [
                                TextFormField(
                                  controller: _title,
                                  maxLength: 150,
                                  textInputAction: TextInputAction.next,
                                  decoration: InputDecoration(
                                    labelText: l10n.announcementTitleLabel,
                                    hintText: l10n.announcementTitleHint,
                                    prefixIcon:
                                        const Icon(Icons.title_rounded),
                                  ),
                                  validator: (value) {
                                    final text = value?.trim() ?? '';
                                    if (text.isEmpty) {
                                      return l10n.announcementTitleRequired;
                                    }
                                    if (text.length > 150) {
                                      return l10n.announcementTitleTooLong;
                                    }
                                    return null;
                                  },
                                ),
                                const SizedBox(height: 8),
                                TextFormField(
                                  controller: _body,
                                  minLines: 6,
                                  maxLines: 14,
                                  textCapitalization:
                                      TextCapitalization.sentences,
                                  decoration: InputDecoration(
                                    labelText: l10n.announcementBodyLabel,
                                    hintText: l10n.announcementBodyHint,
                                    alignLabelWithHint: true,
                                  ),
                                  validator: (value) {
                                    if ((value?.trim() ?? '').isEmpty) {
                                      return l10n.announcementBodyRequired;
                                    }
                                    return null;
                                  },
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: AppSpacing.card),
                          ProjectFormSection(
                            step: 2,
                            title: l10n.announcementStepAudience,
                            child: _audienceSection(context, state),
                          ),
                        ],
                      ),
                    ),
                  ),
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
                onPressed: state.isSubmitting ? null : _submit,
                icon: state.isSubmitting
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2.5),
                      )
                    : Icon(_isEdit ? Icons.check_rounded : Icons.send_rounded),
                label: Text(
                  _isEdit ? l10n.announcementSave : l10n.announcementPublish,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// معاينة حيّة بالبطاقة نفسها.
  Widget _preview(BuildContext context, AnnouncementFormState state) {
    final l10n = AppLocalizations.of(context)!;
    final existing = _existing;
    final title = _title.text.trim();
    final body = _body.text.trim();
    final count = existing != null
        ? existing.recipientCount
        : _audience == AnnouncementAudience.allEmployees
            ? state.members.length
            : _team.length;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n.announcementPreviewTitle,
          style: Theme.of(context).textTheme.labelLarge?.copyWith(
                fontWeight: FontWeight.w800,
                color: context.colors.secondaryText,
              ),
        ),
        const SizedBox(height: 8),
        IgnorePointer(
          child: AnnouncementCard(
            announcement: Announcement(
              id: existing?.id ?? 0,
              title: title.isEmpty ? l10n.announcementPreviewFallback : title,
              body: body.isEmpty ? l10n.announcementBodyHint : body,
              audience: _audience,
              recipientCount: count,
              createdAt: existing?.createdAt ?? DateTime.now(),
            ),
            onTap: null,
          ),
        ),
      ],
    );
  }

  Widget _audienceSection(BuildContext context, AnnouncementFormState state) {
    final l10n = AppLocalizations.of(context)!;
    final colors = context.colors;
    final textTheme = Theme.of(context).textTheme;

    if (_isEdit) {
      return Row(
        children: [
          Icon(Icons.lock_outline_rounded, color: colors.secondaryText),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              l10n.announcementAudienceLocked,
              style: textTheme.bodyMedium?.copyWith(
                color: colors.secondaryText,
              ),
            ),
          ),
        ],
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _AudienceOption(
          icon: Icons.groups_rounded,
          title: l10n.announcementAudienceAll,
          subtitle: l10n.announcementAudienceAllHint,
          selected: _audience == AnnouncementAudience.allEmployees,
          onTap: () => setState(() {
            _audience = AnnouncementAudience.allEmployees;
            _showTeamError = false;
          }),
        ),
        const SizedBox(height: 10),
        _AudienceOption(
          icon: Icons.group_rounded,
          title: l10n.announcementAudienceSelected,
          subtitle: l10n.announcementAudienceSelectedHint,
          selected: _audience == AnnouncementAudience.selectedEmployees,
          onTap: () => setState(
            () => _audience = AnnouncementAudience.selectedEmployees,
          ),
        ),
        if (_audience == AnnouncementAudience.selectedEmployees) ...[
          const SizedBox(height: 14),
          ProjectTeamPicker(
            selected: _team,
            members: state.members,
            membersLoading: state.membersLoading,
            membersFailure: state.membersFailure,
            onRetry: () => context.read<AnnouncementFormCubit>().loadMembers(),
            onChanged: (people) => setState(() {
              _team = people;
              if (people.isNotEmpty) {
                _showTeamError = false;
              }
            }),
          ),
          if (_showTeamError) ...[
            const SizedBox(height: 8),
            Text(
              l10n.announcementNeedRecipients,
              style: textTheme.bodySmall?.copyWith(color: colors.danger),
            ),
          ],
        ],
        const SizedBox(height: 14),
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: colors.surfaceElevated.withValues(alpha: 0.35),
            borderRadius: BorderRadius.circular(AppRadius.card),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Icons.info_outline_rounded,
                  size: 18, color: colors.secondaryText),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  l10n.announcementNotifyHint,
                  style: textTheme.bodySmall?.copyWith(
                    color: colors.secondaryText,
                    height: 1.5,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _AudienceOption extends StatelessWidget {
  const _AudienceOption({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final textTheme = Theme.of(context).textTheme;
    return Material(
      color: selected ? colors.accent.withValues(alpha: 0.16) : colors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.card),
        side: BorderSide(color: selected ? colors.accent : colors.border),
      ),
      child: InkWell(
        customBorder: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.card),
        ),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              Icon(
                selected
                    ? Icons.radio_button_checked_rounded
                    : Icons.radio_button_off_rounded,
                color: selected ? colors.primary : colors.secondaryText,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w800,
                        color: colors.primaryText,
                      ),
                    ),
                    Text(
                      subtitle,
                      style: textTheme.bodySmall?.copyWith(
                        color: colors.secondaryText,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(icon, color: colors.primary),
            ],
          ),
        ),
      ),
    );
  }
}
