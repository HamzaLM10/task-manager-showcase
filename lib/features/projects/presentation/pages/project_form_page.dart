import 'dart:io' show File;

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/files/picked_attachment.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_dimens.dart';
import '../../../../core/widgets/app_feedback.dart';
import '../../../../core/widgets/home_waves_painter.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/project.dart';
import '../../domain/entities/project_draft.dart';
import '../../domain/entities/project_enums.dart';
import '../cubit/project_form_cubit.dart';
import '../widgets/project_form_attachments.dart';
import '../widgets/project_form_choices.dart';
import '../widgets/project_form_preview.dart';
import '../widgets/project_form_schedule.dart';
import '../widgets/project_form_section.dart';
import '../widgets/project_form_team.dart';

/// صفحة إنشاء/تعديل مشروع (نفس الصفحة للحالتين): [project] null = إنشاء.
/// تُغلق بـ pop(Project) عند نجاح الحفظ.
class ProjectFormPage extends StatelessWidget {
  const ProjectFormPage({super.key, this.project});

  final Project? project;

  @override
  Widget build(BuildContext context) {
    return BlocProvider<ProjectFormCubit>(
      create: (_) => getIt<ProjectFormCubit>()..loadMembers(),
      child: _FormView(project: project),
    );
  }
}

class _FormView extends StatefulWidget {
  const _FormView({required this.project});

  final Project? project;

  @override
  State<_FormView> createState() => _FormViewState();
}

class _FormViewState extends State<_FormView> {
  static const int _maxFiles = 10;
  static const int _maxFileBytes = 10 * 1024 * 1024;

  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _name;
  late final TextEditingController _description;
  late ProjectPriority _priority;
  late ProjectStatus _status;
  late DateTimeRange _range;
  late List<ProjectPerson> _team;
  late List<ProjectAttachment> _existing;
  final List<ProjectAttachment> _removed = [];
  final List<PickedAttachment> _newFiles = [];

  // لقطة الحالة الأولية لاكتشاف التغييرات غير المحفوظة.
  late final String _initialSignature;
  bool _allowPop = false;

  bool get _isEdit => widget.project != null;

  @override
  void initState() {
    super.initState();
    final project = widget.project;
    final today = DateTime.now();
    final startDay = DateTime(today.year, today.month, today.day);

    _name = TextEditingController(text: project?.name ?? '');
    _description = TextEditingController(text: project?.description ?? '');
    _priority = project?.priority ?? ProjectPriority.medium;
    _status = project?.status ?? ProjectStatus.notStarted;
    final start = project?.startDate ?? startDay;
    final end = project?.endDate ?? startDay.add(const Duration(days: 7));
    _range = DateTimeRange(
      start: DateTime(start.year, start.month, start.day),
      end: DateTime(end.year, end.month, end.day)
              .isBefore(DateTime(start.year, start.month, start.day))
          ? DateTime(start.year, start.month, start.day)
          : DateTime(end.year, end.month, end.day),
    );
    _team = [...?project?.developers];
    _existing = [...?project?.attachments];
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
        _priority.name,
        _status.name,
        _range.start.millisecondsSinceEpoch,
        _range.end.millisecondsSinceEpoch,
        _team.map((p) => p.id).join(','),
        _removed.length,
        _newFiles.map((f) => f.path).join(','),
      ].join('|');

  bool get _dirty => _signature() != _initialSignature;

  Project get _previewProject {
    final name = _name.text.trim();
    final end = _range.end;
    return Project(
      id: 0,
      name: name.isEmpty
          ? AppLocalizations.of(context)!.projectFormPreviewName
          : name,
      description: _description.text.trim(),
      priority: _priority,
      status: _status,
      startDate: _range.start,
      endDate: DateTime(end.year, end.month, end.day, 23, 59),
      developers: _team,
    );
  }

  Future<void> _pickRange() async {
    final now = DateTime.now();
    final earliest = now.subtract(const Duration(days: 365));
    final picked = await showDateRangePicker(
      context: context,
      initialDateRange: _range,
      firstDate: _range.start.isBefore(earliest) ? _range.start : earliest,
      lastDate: now.add(const Duration(days: 365 * 5)),
    );
    if (picked != null) {
      setState(() => _range = picked);
    }
  }

  void _applyPreset(int days) {
    setState(() {
      _range = DateTimeRange(
        start: _range.start,
        end: _range.start.add(Duration(days: days - 1)),
      );
    });
  }

  Future<void> _pickFiles() async {
    final l10n = AppLocalizations.of(context)!;
    final result = await FilePicker.pickFiles();
    if (result == null || result.isEmpty || !mounted) {
      return;
    }
    var skippedLimit = false;
    for (final file in result) {
      final path = file.path;
      if (path == null || _newFiles.any((f) => f.path == path)) {
        continue;
      }
      if (_existing.length + _newFiles.length >= _maxFiles) {
        skippedLimit = true;
        break;
      }
      final size = await File(path).length();
      if (!mounted) {
        return;
      }
      if (size > _maxFileBytes) {
        showMessage(context, l10n.commentFileTooLarge(file.name));
        continue;
      }
      setState(() {
        _newFiles.add(PickedAttachment(path: path, name: file.name, size: size));
      });
    }
    if (skippedLimit && mounted) {
      showMessage(context, l10n.projectFormMaxFiles(_maxFiles));
    }
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }
    final l10n = AppLocalizations.of(context)!;
    final cubit = context.read<ProjectFormCubit>();
    final start = _range.start;
    final end = _range.end;

    final draft = ProjectDraft(
      name: _name.text.trim(),
      description: _description.text.trim(),
      priority: _priority,
      status: _status,
      startDate: DateTime(start.year, start.month, start.day),
      endDate: DateTime(end.year, end.month, end.day, 23, 59),
      developerIds: [for (final person in _team) person.id],
      newFiles: List.of(_newFiles),
      deleteAttachmentIds: [for (final item in _removed) item.id],
    );

    final result = await cubit.submit(draft, projectId: widget.project?.id);
    if (!mounted) {
      return;
    }
    result.fold(
      (failure) => showFailure(context, failure),
      (saved) {
        showMessage(
          context,
          _isEdit ? l10n.projectUpdated : l10n.projectCreated,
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
    final state = context.watch<ProjectFormCubit>().state;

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
              height: 260,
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
                            _isEdit ? l10n.projectFormEditTitle : l10n.newProject,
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
                          ProjectFormPreview(project: _previewProject),
                          const SizedBox(height: AppSpacing.card),
                          ProjectFormSection(
                            step: 1,
                            title: l10n.projectFormBasics,
                            child: Column(
                              children: [
                                TextFormField(
                                  controller: _name,
                                  maxLength: 255,
                                  textInputAction: TextInputAction.next,
                                  decoration: InputDecoration(
                                    labelText: l10n.projectNameLabel,
                                    hintText: l10n.projectNameHint,
                                  ),
                                  validator: (value) {
                                    final text = value?.trim() ?? '';
                                    if (text.isEmpty) {
                                      return l10n.projectNameRequired;
                                    }
                                    if (text.length > 255) {
                                      return l10n.projectNameTooLong;
                                    }
                                    return null;
                                  },
                                ),
                                const SizedBox(height: 8),
                                TextFormField(
                                  controller: _description,
                                  minLines: 3,
                                  maxLines: 6,
                                  textCapitalization:
                                      TextCapitalization.sentences,
                                  decoration: InputDecoration(
                                    labelText: l10n.projectDescriptionTitle,
                                    hintText: l10n.projectDescriptionHint,
                                    alignLabelWithHint: true,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: AppSpacing.card),
                          ProjectFormSection(
                            step: 2,
                            title: l10n.projectFormSchedule,
                            child: ProjectSchedulePicker(
                              range: _range,
                              onPick: _pickRange,
                              onPreset: _applyPreset,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.card),
                          ProjectFormSection(
                            step: 3,
                            title: l10n.projectFormStatusPriority,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  l10n.projectStatusLabel,
                                  style: textTheme.labelLarge?.copyWith(
                                    color: colors.secondaryText,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                ProjectStatusPicker(
                                  value: _status,
                                  onChanged: (v) => setState(() => _status = v),
                                ),
                                const SizedBox(height: 16),
                                Text(
                                  l10n.projectPriorityLabel,
                                  style: textTheme.labelLarge?.copyWith(
                                    color: colors.secondaryText,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                ProjectPriorityPicker(
                                  value: _priority,
                                  onChanged: (v) =>
                                      setState(() => _priority = v),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: AppSpacing.card),
                          ProjectFormSection(
                            step: 4,
                            title: l10n.projectFormTeam,
                            trailing: Text(
                              '${_team.length}',
                              style: textTheme.labelLarge?.copyWith(
                                color: colors.secondaryText,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            child: ProjectTeamPicker(
                              selected: _team,
                              members: state.members,
                              membersLoading: state.membersLoading,
                              membersFailure: state.membersFailure,
                              onRetry: () =>
                                  context.read<ProjectFormCubit>().loadMembers(),
                              onChanged: (people) =>
                                  setState(() => _team = people),
                            ),
                          ),
                          const SizedBox(height: AppSpacing.card),
                          ProjectFormSection(
                            step: 5,
                            title: l10n.projectFormAttachments,
                            child: ProjectAttachmentsPicker(
                              existing: _existing,
                              newFiles: _newFiles,
                              maxFiles: _maxFiles,
                              onAdd: _pickFiles,
                              onRemoveExisting: (item) => setState(() {
                                _existing.remove(item);
                                _removed.add(item);
                              }),
                              onRemoveNew: (file) =>
                                  setState(() => _newFiles.remove(file)),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.screen,
                      10,
                      AppSpacing.screen,
                      12,
                    ),
                    decoration: BoxDecoration(
                      color: colors.surface,
                      border: Border(top: BorderSide(color: colors.border)),
                    ),
                    child: SizedBox(
                      width: double.infinity,
                      height: 52,
                      child: FilledButton(
                        onPressed: state.isSubmitting ? null : _submit,
                        style: FilledButton.styleFrom(
                          backgroundColor: colors.primary,
                          foregroundColor: colors.onPrimary,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(18),
                          ),
                        ),
                        child: state.isSubmitting
                            ? SizedBox(
                                width: 22,
                                height: 22,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2.4,
                                  color: colors.onPrimary,
                                ),
                              )
                            : Text(
                                _isEdit
                                    ? l10n.projectFormSave
                                    : l10n.projectFormCreate,
                                style: textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.w800,
                                  color: colors.onPrimary,
                                ),
                              ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
