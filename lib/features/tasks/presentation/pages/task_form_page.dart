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
import '../../../projects/domain/entities/project.dart';
import '../../../projects/domain/entities/project_enums.dart';
import '../../../projects/presentation/widgets/project_form_attachments.dart';
import '../../../projects/presentation/widgets/project_form_choices.dart';
import '../../../projects/presentation/widgets/project_form_schedule.dart';
import '../../../projects/presentation/widgets/project_form_section.dart';
import '../../../projects/presentation/widgets/project_form_team.dart';
import '../../domain/entities/task.dart';
import '../../domain/entities/task_draft.dart';
import '../cubit/task_form_cubit.dart';
import '../widgets/task_form_preview.dart';

/// معاملات نموذج المهمة: [task] موجودة = تعديل. وإلا إنشاء: مستقل، أو داخل
/// مشروع إن مُرّر [projectId] (و[projectName] لعرضه). مشروع المهمة لا يتغير
/// عند التعديل.
class TaskFormArgs {
  const TaskFormArgs({this.task, this.projectId, this.projectName});

  final Task? task;
  final int? projectId;
  final String? projectName;
}

/// صفحة إنشاء/تعديل مهمة (نفس الصفحة للحالتين). تُغلق بـ pop(Task) عند نجاح
/// الحفظ.
class TaskFormPage extends StatelessWidget {
  const TaskFormPage({super.key, this.args = const TaskFormArgs()});

  final TaskFormArgs args;

  @override
  Widget build(BuildContext context) {
    return BlocProvider<TaskFormCubit>(
      create: (_) => getIt<TaskFormCubit>()..loadMembers(),
      child: _FormView(args: args),
    );
  }
}

class _FormView extends StatefulWidget {
  const _FormView({required this.args});

  final TaskFormArgs args;

  @override
  State<_FormView> createState() => _FormViewState();
}

class _FormViewState extends State<_FormView> {
  static const int _maxFiles = 10;
  static const int _maxFileBytes = 10 * 1024 * 1024;

  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _title;
  late final TextEditingController _description;
  late ProjectPriority _priority;
  // الحالة لا تُحرَّر هنا (السيرفر يمنع إرسالها)؛ للمعاينة فقط.
  late final ProjectStatus _status;
  late DateTimeRange _range;
  late List<ProjectPerson> _team;
  late List<ProjectAttachment> _existing;
  final List<ProjectAttachment> _removed = [];
  final List<PickedAttachment> _newFiles = [];
  bool _teamError = false;

  // لقطة الحالة الأولية لاكتشاف التغييرات غير المحفوظة.
  late final String _initialSignature;
  bool _allowPop = false;

  Task? get _task => widget.args.task;
  bool get _isEdit => _task != null;
  int? get _projectId => _task?.project?.id ?? widget.args.projectId;
  String? get _projectName => _task?.project?.name ?? widget.args.projectName;

  @override
  void initState() {
    super.initState();
    final task = _task;
    final today = DateTime.now();
    final startDay = DateTime(today.year, today.month, today.day);

    _title = TextEditingController(text: task?.title ?? '');
    _description = TextEditingController(text: task?.description ?? '');
    _priority = task?.priority ?? ProjectPriority.medium;
    _status = task?.status ?? ProjectStatus.notStarted;
    final start = task?.startDate ?? startDay;
    final end = task?.endDate ?? startDay.add(const Duration(days: 7));
    final startOnly = DateTime(start.year, start.month, start.day);
    final endOnly = DateTime(end.year, end.month, end.day);
    _range = DateTimeRange(
      start: startOnly,
      end: endOnly.isBefore(startOnly) ? startOnly : endOnly,
    );
    _team = [...?task?.people];
    _existing = [...?task?.attachments];
    _initialSignature = _signature();
    _title.addListener(_rebuild);
    _description.addListener(_rebuild);
  }

  @override
  void dispose() {
    _title.dispose();
    _description.dispose();
    super.dispose();
  }

  void _rebuild() => setState(() {});

  String _signature() => [
        _title.text.trim(),
        _description.text.trim(),
        _priority.name,
        _range.start.millisecondsSinceEpoch,
        _range.end.millisecondsSinceEpoch,
        _team.map((p) => p.id).join(','),
        _removed.length,
        _newFiles.map((f) => f.path).join(','),
      ].join('|');

  bool get _dirty => _signature() != _initialSignature;

  /// المعاينة: نحتفظ بحالة إنجاز المسؤولين الحاليين عند التعديل، والجدد
  /// يبدؤون "لم يبدأ".
  Task get _previewTask {
    final title = _title.text.trim();
    final end = _range.end;
    final known = {
      for (final assignee in _task?.assignees ?? const <TaskAssignee>[])
        assignee.person.id: assignee,
    };
    final projectId = _projectId;
    return Task(
      id: 0,
      title: title.isEmpty
          ? AppLocalizations.of(context)!.taskFormPreviewName
          : title,
      description: _description.text.trim(),
      priority: _priority,
      status: _status,
      startDate: _range.start,
      endDate: DateTime(end.year, end.month, end.day, 23, 59),
      project: projectId == null
          ? null
          : TaskProjectRef(id: projectId, name: _projectName ?? ''),
      assignees: [
        for (final person in _team)
          known[person.id] ??
              TaskAssignee(person: person, status: ProjectStatus.notStarted),
      ],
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
    final l10n = AppLocalizations.of(context)!;
    final valid = _formKey.currentState?.validate() ?? false;
    // المسؤول إجباري في الـ API (موظف واحد على الأقل).
    if (_team.isEmpty) {
      setState(() => _teamError = true);
      showMessage(context, l10n.taskTeamRequired);
      return;
    }
    if (!valid) {
      return;
    }
    final cubit = context.read<TaskFormCubit>();
    final start = _range.start;
    final end = _range.end;

    final draft = TaskDraft(
      title: _title.text.trim(),
      description: _description.text.trim(),
      priority: _priority,
      startDate: DateTime(start.year, start.month, start.day),
      endDate: DateTime(end.year, end.month, end.day, 23, 59),
      developerIds: [for (final person in _team) person.id],
      newFiles: List.of(_newFiles),
      deleteAttachmentIds: [for (final item in _removed) item.id],
    );

    final result = await cubit.submit(
      draft,
      taskId: _task?.id,
      projectId: _projectId,
    );
    if (!mounted) {
      return;
    }
    result.fold(
      (failure) => showFailure(context, failure),
      (saved) {
        showMessage(context, _isEdit ? l10n.taskUpdated : l10n.taskCreated);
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
    final state = context.watch<TaskFormCubit>().state;
    final projectName = _projectName;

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
                            _isEdit ? l10n.taskFormEditTitle : l10n.newTask,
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
                          if (projectName != null && projectName.isNotEmpty) ...[
                            _ProjectChip(name: projectName),
                            const SizedBox(height: 12),
                          ],
                          TaskFormPreview(task: _previewTask),
                          const SizedBox(height: AppSpacing.card),
                          ProjectFormSection(
                            step: 1,
                            title: l10n.projectFormBasics,
                            child: Column(
                              children: [
                                TextFormField(
                                  controller: _title,
                                  maxLength: 255,
                                  textInputAction: TextInputAction.next,
                                  decoration: InputDecoration(
                                    labelText: l10n.taskTitleLabel,
                                    hintText: l10n.taskTitleHint,
                                  ),
                                  validator: (value) {
                                    final text = value?.trim() ?? '';
                                    if (text.isEmpty) {
                                      return l10n.taskTitleRequired;
                                    }
                                    if (text.length > 255) {
                                      return l10n.taskTitleTooLong;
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
                                    hintText: l10n.taskDescriptionHint,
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
                            title: l10n.projectPriorityLabel,
                            child: ProjectPriorityPicker(
                              value: _priority,
                              onChanged: (v) => setState(() => _priority = v),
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
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                ProjectTeamPicker(
                                  selected: _team,
                                  members: state.members,
                                  membersLoading: state.membersLoading,
                                  membersFailure: state.membersFailure,
                                  onRetry: () =>
                                      context.read<TaskFormCubit>().loadMembers(),
                                  onChanged: (people) => setState(() {
                                    _team = people;
                                    _teamError = false;
                                  }),
                                ),
                                if (_teamError && _team.isEmpty) ...[
                                  const SizedBox(height: 8),
                                  Text(
                                    l10n.taskTeamRequired,
                                    style: textTheme.bodySmall?.copyWith(
                                      color: colors.danger,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ],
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
                                    : l10n.taskFormCreate,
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

/// شريحة تُظهر المشروع الذي تُنشأ/تنتمي إليه المهمة (ثابت لا يتغير).
class _ProjectChip extends StatelessWidget {
  const _ProjectChip({required this.name});

  final String name;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = context.colors;
    final textTheme = Theme.of(context).textTheme;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: colors.accent.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(AppRadius.input),
        border: Border.all(color: colors.accent.withValues(alpha: 0.5)),
      ),
      child: Row(
        children: [
          Icon(Icons.folder_rounded, size: 18, color: colors.primary),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              l10n.taskFormInProject(name),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: textTheme.labelLarge?.copyWith(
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
