import 'dart:io' show File;

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/files/picked_attachment.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_dimens.dart';
import '../../../../core/widgets/action_buttons.dart';
import '../../../../core/widgets/app_feedback.dart';
import '../../../../core/widgets/home_waves_painter.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../projects/presentation/widgets/project_form_section.dart';
import '../../domain/entities/archive_document.dart';
import '../cubit/archive_form_cubit.dart';
import '../widgets/archive_card.dart';
import '../widgets/archive_pill.dart';
import '../widgets/archive_visuals.dart';

const int _maxFileBytes = 10 * 1024 * 1024;
const List<int> _notifyPresets = [7, 15, 30, 60, 90];

/// وسائط النموذج: [document] غير null = تعديل.
class ArchiveFormArgs {
  const ArchiveFormArgs({this.document});

  final ArchiveDocument? document;
}

/// نموذج إضافة/تعديل مستند أرشيف: صفحة كاملة على الـ root navigator. تُغلق
/// بـ pop(ArchiveDocument) عند نجاح الحفظ.
class ArchiveFormPage extends StatelessWidget {
  const ArchiveFormPage({super.key, required this.args});

  final ArchiveFormArgs args;

  @override
  Widget build(BuildContext context) {
    return BlocProvider<ArchiveFormCubit>(
      create: (_) => getIt<ArchiveFormCubit>()..loadCategories(),
      child: _FormView(args: args),
    );
  }
}

class _FormView extends StatefulWidget {
  const _FormView({required this.args});

  final ArchiveFormArgs args;

  @override
  State<_FormView> createState() => _FormViewState();
}

class _FormViewState extends State<_FormView> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _name;
  late final TextEditingController _reference;
  late final TextEditingController _authority;
  late final TextEditingController _notes;
  late final TextEditingController _customDays;
  int? _categoryId;
  DateTime? _issuedOn;
  DateTime? _expiresOn;
  late bool _isPermanent;
  int? _notifyDays;
  bool _customNotify = false;
  PickedAttachment? _file;
  late final String _initialSignature;
  bool _showFileError = false;
  bool _showExpiryError = false;
  bool _allowPop = false;

  ArchiveDocument? get _existing => widget.args.document;
  bool get _isEdit => _existing != null;

  @override
  void initState() {
    super.initState();
    final existing = _existing;
    _name = TextEditingController(text: existing?.name ?? '');
    _reference = TextEditingController(text: existing?.referenceNumber ?? '');
    _authority = TextEditingController(text: existing?.issuingAuthority ?? '');
    _notes = TextEditingController(text: existing?.notes ?? '');
    _categoryId = existing?.category?.id;
    _issuedOn = existing?.issuedOn;
    _expiresOn = existing?.expiresOn;
    _isPermanent = existing?.isPermanent ?? false;
    // الإضافة: 30 يوماً افتراضياً (كما في التصميم). التعديل: القيمة المحفوظة.
    _notifyDays = existing == null ? 30 : existing.notifyBeforeDays;
    final days = _notifyDays;
    _customNotify = days != null && !_notifyPresets.contains(days);
    _customDays = TextEditingController(
      text: _customNotify ? '$days' : '',
    );
    _initialSignature = _signature();
    for (final c in [_name, _reference, _authority, _notes]) {
      c.addListener(_rebuild);
    }
  }

  @override
  void dispose() {
    _name.dispose();
    _reference.dispose();
    _authority.dispose();
    _notes.dispose();
    _customDays.dispose();
    super.dispose();
  }

  void _rebuild() => setState(() {});

  String _signature() => [
        _name.text.trim(),
        _reference.text.trim(),
        _authority.text.trim(),
        _notes.text.trim(),
        _categoryId ?? '',
        _issuedOn?.toIso8601String() ?? '',
        _expiresOn?.toIso8601String() ?? '',
        _isPermanent,
        _notifyDays ?? '',
        _file?.path ?? '',
      ].join('|');

  bool get _dirty => _signature() != _initialSignature;

  Future<void> _pickFile() async {
    final l10n = AppLocalizations.of(context)!;
    final result = await FilePicker.pickFiles();
    if (result == null || result.isEmpty || !mounted) {
      return;
    }
    final picked = result.first;
    final path = picked.path;
    if (path == null) {
      return;
    }
    final size = await File(path).length();
    if (!mounted) {
      return;
    }
    if (size > _maxFileBytes) {
      showMessage(context, l10n.commentFileTooLarge(picked.name));
      return;
    }
    setState(() {
      _file = PickedAttachment(path: path, name: picked.name, size: size);
      _showFileError = false;
    });
  }

  Future<void> _pickDate({required bool issue}) async {
    final now = DateTime.now();
    final current = issue ? _issuedOn : _expiresOn;
    final picked = await showDatePicker(
      context: context,
      initialDate: current ?? now,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked == null || !mounted) {
      return;
    }
    setState(() {
      if (issue) {
        _issuedOn = picked;
      } else {
        _expiresOn = picked;
        _showExpiryError = false;
      }
    });
  }

  Future<void> _addCategory() async {
    final name = await showDialog<String>(
      context: context,
      builder: (_) => const _CategoryNameDialog(),
    );
    if (name == null || !mounted) {
      return;
    }
    final result = await context.read<ArchiveFormCubit>().createCategory(name);
    if (!mounted) {
      return;
    }
    result.fold(
      (failure) => showFailure(context, failure),
      (created) => setState(() => _categoryId = created.id),
    );
  }

  Future<void> _submit() async {
    final l10n = AppLocalizations.of(context)!;
    final formOk = _formKey.currentState?.validate() ?? false;
    final needsFile = !_isEdit && _file == null;
    final needsExpiry = !_isPermanent && _expiresOn == null;
    if (needsFile || needsExpiry) {
      setState(() {
        _showFileError = needsFile;
        _showExpiryError = needsExpiry;
      });
    }
    final issued = _issuedOn;
    final expires = _expiresOn;
    final beforeIssue = !_isPermanent &&
        issued != null &&
        expires != null &&
        expires.isBefore(issued);
    if (!formOk || needsFile || needsExpiry || beforeIssue) {
      return;
    }

    final cubit = context.read<ArchiveFormCubit>();
    final file = _file;
    final draft = ArchiveDocumentDraft(
      name: _name.text.trim(),
      categoryId: _categoryId,
      referenceNumber: _reference.text.trim(),
      issuingAuthority: _authority.text.trim(),
      notes: _notes.text.trim(),
      issuedOn: _issuedOn,
      isPermanent: _isPermanent,
      expiresOn: _isPermanent ? null : _expiresOn,
      notifyBeforeDays: _isPermanent ? null : _notifyDays,
      filePath: file?.path,
      fileName: file?.name,
    );
    final existing = _existing;
    final result = existing == null
        ? await cubit.publish(draft)
        : await cubit.update(existing.id, draft);
    if (!mounted) {
      return;
    }
    result.fold(
      (failure) => showFailure(context, failure),
      (saved) {
        showMessage(
          context,
          _isEdit ? l10n.archiveUpdated : l10n.archiveAdded,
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
    final state = context.watch<ArchiveFormCubit>().state;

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
                                ? l10n.archiveFormEditTitle
                                : l10n.archiveFormNewTitle,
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
                            title: l10n.archiveStepBasics,
                            child: _basicsSection(context, state),
                          ),
                          const SizedBox(height: AppSpacing.card),
                          ProjectFormSection(
                            step: 2,
                            title: l10n.archiveStepFile,
                            child: _fileSection(context),
                          ),
                          const SizedBox(height: AppSpacing.card),
                          ProjectFormSection(
                            step: 3,
                            title: l10n.archiveStepDates,
                            child: _datesSection(context),
                          ),
                          const SizedBox(height: AppSpacing.card),
                          ProjectFormSection(
                            step: 4,
                            title: l10n.archiveStepNotes,
                            child: TextFormField(
                              controller: _notes,
                              minLines: 4,
                              maxLines: 10,
                              maxLength: 5000,
                              textCapitalization:
                                  TextCapitalization.sentences,
                              decoration: InputDecoration(
                                hintText: l10n.archiveNotesHint,
                                alignLabelWithHint: true,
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
                    : const Icon(Icons.save_rounded),
                label: Text(l10n.archiveSave),
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// الحالة المتوقعة للمعاينة (السيرفر هو الحَكَم بعد الحفظ).
  ({ArchiveStatus status, int? days}) _previewStatus() {
    if (_isPermanent) {
      return (status: ArchiveStatus.permanent, days: null);
    }
    final expires = _expiresOn;
    if (expires == null) {
      return (status: ArchiveStatus.valid, days: null);
    }
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final days = DateTime(expires.year, expires.month, expires.day)
        .difference(today)
        .inDays;
    if (days < 0) {
      return (status: ArchiveStatus.expired, days: days);
    }
    final threshold = _notifyDays ?? 30;
    return (
      status: days <= threshold
          ? ArchiveStatus.expiringSoon
          : ArchiveStatus.valid,
      days: days,
    );
  }

  /// معاينة حيّة بالبطاقة نفسها.
  Widget _preview(BuildContext context, ArchiveFormState state) {
    final l10n = AppLocalizations.of(context)!;
    final existing = _existing;
    final name = _name.text.trim();
    final file = _file;
    final preview = _previewStatus();
    final reference = _reference.text.trim();

    ArchiveCategoryRef? category;
    for (final item in state.categories) {
      if (item.id == _categoryId) {
        category = ArchiveCategoryRef(id: item.id, name: item.name);
      }
    }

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
          child: ArchiveCard(
            document: ArchiveDocument(
              id: existing?.id ?? 0,
              name: name.isEmpty ? l10n.archivePreviewFallback : name,
              file: ArchiveFile(
                name: file?.name ?? existing?.file.name ?? '—',
                mimeType: file == null ? existing?.file.mimeType ?? '' : '',
                sizeBytes: file?.size ?? existing?.file.sizeBytes ?? 0,
              ),
              status: preview.status,
              isPermanent: _isPermanent,
              category: category,
              referenceNumber: reference.isEmpty ? null : reference,
              issuedOn: _issuedOn,
              expiresOn: _isPermanent ? null : _expiresOn,
              daysRemaining: preview.days,
              createdAt: existing?.createdAt ?? DateTime.now(),
            ),
            onTap: null,
          ),
        ),
      ],
    );
  }

  Widget _basicsSection(BuildContext context, ArchiveFormState state) {
    final l10n = AppLocalizations.of(context)!;
    final colors = context.colors;
    final textTheme = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextFormField(
          controller: _name,
          maxLength: 255,
          textInputAction: TextInputAction.next,
          decoration: InputDecoration(
            labelText: l10n.archiveNameLabel,
            hintText: l10n.archiveNameHint,
            prefixIcon: const Icon(Icons.title_rounded),
          ),
          validator: (value) {
            final text = value?.trim() ?? '';
            return text.isEmpty ? l10n.archiveNameRequired : null;
          },
        ),
        const SizedBox(height: 8),
        TextFormField(
          controller: _reference,
          maxLength: 255,
          textInputAction: TextInputAction.next,
          decoration: InputDecoration(
            labelText: l10n.archiveReferenceLabel,
            hintText: l10n.archiveReferenceHint,
            prefixIcon: const Icon(Icons.tag_rounded),
          ),
        ),
        const SizedBox(height: 8),
        TextFormField(
          controller: _authority,
          maxLength: 255,
          textInputAction: TextInputAction.done,
          decoration: InputDecoration(
            labelText: l10n.archiveAuthorityLabel,
            hintText: l10n.archiveAuthorityHint,
            prefixIcon: const Icon(Icons.account_balance_rounded),
          ),
        ),
        const SizedBox(height: 12),
        Text(
          l10n.archiveCategoryLabel,
          style: textTheme.labelLarge?.copyWith(
            fontWeight: FontWeight.w800,
            color: colors.secondaryText,
          ),
        ),
        const SizedBox(height: 8),
        if (state.categoriesLoading && state.categories.isEmpty)
          const LinearProgressIndicator(minHeight: 2)
        else
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              ArchivePill(
                label: l10n.archiveNoCategory,
                selected: _categoryId == null,
                onTap: () => setState(() => _categoryId = null),
              ),
              for (final category in state.categories)
                ArchivePill(
                  label: category.name,
                  icon: Icons.folder_rounded,
                  selected: _categoryId == category.id,
                  onTap: () => setState(() => _categoryId = category.id),
                ),
              _AddCategoryPill(
                busy: state.isCreatingCategory,
                onTap: _addCategory,
              ),
            ],
          ),
        if (state.categoriesFailure != null && state.categories.isEmpty) ...[
          const SizedBox(height: 4),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: TextButton.icon(
              onPressed: () => context.read<ArchiveFormCubit>().loadCategories(),
              icon: const Icon(Icons.refresh_rounded),
              label: Text(l10n.retry),
            ),
          ),
        ],
      ],
    );
  }

  Widget _datesSection(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = context.colors;
    final textTheme = Theme.of(context).textTheme;
    final issued = _issuedOn;
    final expires = _expiresOn;
    final beforeIssue = !_isPermanent &&
        issued != null &&
        expires != null &&
        expires.isBefore(issued);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _DateField(
          label: l10n.archiveIssuedOn,
          value: issued == null ? null : formatArchiveDate(context, issued),
          onTap: () => _pickDate(issue: true),
          onClear: () => setState(() => _issuedOn = null),
        ),
        const SizedBox(height: 12),
        _PermanentToggle(
          label: l10n.archivePermanentLabel,
          value: _isPermanent,
          onChanged: (value) => setState(() {
            _isPermanent = value;
            if (value) {
              _showExpiryError = false;
            }
          }),
        ),
        if (!_isPermanent) ...[
          const SizedBox(height: 12),
          _DateField(
            label: l10n.archiveExpiresOn,
            value: expires == null ? null : formatArchiveDate(context, expires),
            errorText: beforeIssue
                ? l10n.archiveExpiryBeforeIssue
                : (_showExpiryError ? l10n.archiveExpiryRequired : null),
            onTap: () => _pickDate(issue: false),
            onClear: () => setState(() => _expiresOn = null),
          ),
          const SizedBox(height: 16),
          Text(
            l10n.archiveNotifyLabel,
            style: textTheme.labelLarge?.copyWith(
              fontWeight: FontWeight.w800,
              color: colors.secondaryText,
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final days in _notifyPresets)
                ArchivePill(
                  label: l10n.archiveNotifyDays(days),
                  selected: !_customNotify && _notifyDays == days,
                  onTap: () => setState(() {
                    _customNotify = false;
                    _notifyDays = days;
                  }),
                ),
              ArchivePill(
                label: l10n.archiveNotifyCustom,
                selected: _customNotify,
                onTap: () => setState(() {
                  _customNotify = true;
                  _notifyDays = int.tryParse(_customDays.text.trim());
                }),
              ),
            ],
          ),
          if (_customNotify) ...[
            const SizedBox(height: 10),
            TextFormField(
              controller: _customDays,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: l10n.archiveNotifyCustomLabel,
                prefixIcon: const Icon(Icons.notifications_active_outlined),
              ),
              onChanged: (value) =>
                  setState(() => _notifyDays = int.tryParse(value.trim())),
              validator: (value) {
                final days = int.tryParse(value?.trim() ?? '');
                if (days == null || days < 1 || days > 365) {
                  return l10n.archiveNotifyInvalid;
                }
                return null;
              },
            ),
          ],
        ],
      ],
    );
  }

  Widget _fileSection(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = context.colors;
    final textTheme = Theme.of(context).textTheme;
    final existing = _existing;
    final file = _file;

    if (file != null) {
      return _FileTile(
        name: file.name,
        size: file.size,
        type: ArchiveFile(name: file.name, mimeType: '', sizeBytes: file.size)
            .type,
        onRemove: () => setState(() => _file = null),
      );
    }

    if (existing != null) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _FileTile(
            name: existing.file.name,
            size: existing.file.sizeBytes,
            type: existing.file.type,
            onRemove: null,
          ),
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            child: OutlinedActionButton(
              label: l10n.archiveReplaceFile,
              icon: Icons.swap_horiz_rounded,
              onPressed: _pickFile,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            l10n.archiveKeepFile,
            style: textTheme.bodySmall?.copyWith(color: colors.secondaryText),
          ),
        ],
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        CustomPaint(
          painter: _DashedBorderPainter(
            color: colors.accent.withValues(alpha: 0.8),
            radius: 18,
          ),
          child: Material(
            color: colors.accent.withValues(alpha: 0.08),
            borderRadius: BorderRadius.circular(18),
            child: InkWell(
              borderRadius: BorderRadius.circular(18),
              onTap: _pickFile,
              child: Padding(
                padding:
                    const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
                child: SizedBox(
                  width: double.infinity,
                  child: Column(
                    children: [
                      Container(
                        width: 64,
                        height: 64,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: colors.accent.withValues(alpha: 0.22),
                        ),
                        child: Icon(
                          Icons.cloud_upload_outlined,
                          size: 32,
                          color: colors.primary,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        l10n.archivePickFile,
                        textAlign: TextAlign.center,
                        style: textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w800,
                          color: colors.primaryText,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        l10n.archiveFileHint,
                        textAlign: TextAlign.center,
                        style: textTheme.bodySmall?.copyWith(
                          color: colors.secondaryText,
                          height: 1.5,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
        if (_showFileError) ...[
          const SizedBox(height: 8),
          Text(
            l10n.archiveFileRequired,
            style: textTheme.bodySmall?.copyWith(color: colors.danger),
          ),
        ],
      ],
    );
  }
}

/// حقل تاريخ بشكل حقول النموذج (يفتح منتقي التاريخ عند الضغط).
class _DateField extends StatelessWidget {
  const _DateField({
    required this.label,
    required this.value,
    required this.onTap,
    required this.onClear,
    this.errorText,
  });

  final String label;
  final String? value;
  final VoidCallback onTap;
  final VoidCallback onClear;
  final String? errorText;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return InkWell(
      borderRadius: BorderRadius.circular(AppRadius.input),
      onTap: onTap,
      child: InputDecorator(
        isEmpty: value == null,
        decoration: InputDecoration(
          labelText: label,
          errorText: errorText,
          prefixIcon: const Icon(Icons.calendar_today_rounded),
          suffixIcon: value == null
              ? null
              : IconButton(
                  onPressed: onClear,
                  icon: const Icon(Icons.close_rounded),
                ),
        ),
        child: Text(
          value ?? '',
          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                color: colors.primaryText,
              ),
        ),
      ),
    );
  }
}

/// مربع "مستند دائم": صف مخصص (بلا CheckboxListTile) داخل Material شفاف
/// ليظهر أثر الضغط فوق حاوية القسم.
class _PermanentToggle extends StatelessWidget {
  const _PermanentToggle({
    required this.label,
    required this.value,
    required this.onChanged,
  });

  final String label;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Material(
      type: MaterialType.transparency,
      child: InkWell(
        borderRadius: BorderRadius.circular(AppRadius.input),
        onTap: () => onChanged(!value),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Row(
            children: [
              Checkbox(
                value: value,
                onChanged: (checked) => onChanged(checked ?? false),
              ),
              Expanded(
                child: Text(
                  label,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: colors.primaryText,
                      ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AddCategoryPill extends StatelessWidget {
  const _AddCategoryPill({required this.busy, required this.onTap});

  final bool busy;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = context.colors;
    return Material(
      color: colors.accent.withValues(alpha: 0.2),
      shape: const StadiumBorder(),
      child: InkWell(
        customBorder: const StadiumBorder(),
        onTap: busy ? null : onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (busy)
                const SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              else
                Icon(Icons.add_rounded, size: 16, color: colors.primary),
              const SizedBox(width: 6),
              Text(
                l10n.archiveAddCategory,
                style: Theme.of(context).textTheme.labelLarge?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: colors.primaryText,
                    ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// حوار اسم تصنيف جديد (يملك الـ controller ويتخلص منه).
class _CategoryNameDialog extends StatefulWidget {
  const _CategoryNameDialog();

  @override
  State<_CategoryNameDialog> createState() => _CategoryNameDialogState();
}

class _CategoryNameDialogState extends State<_CategoryNameDialog> {
  final TextEditingController _controller = TextEditingController();
  bool _showError = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    final name = _controller.text.trim();
    if (name.isEmpty) {
      setState(() => _showError = true);
      return;
    }
    Navigator.of(context).pop(name);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return AlertDialog(
      title: Text(l10n.archiveAddCategory),
      content: TextField(
        controller: _controller,
        autofocus: true,
        maxLength: 100,
        textInputAction: TextInputAction.done,
        onSubmitted: (_) => _submit(),
        decoration: InputDecoration(
          labelText: l10n.archiveCategoryNameLabel,
          errorText: _showError ? l10n.fieldRequired : null,
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.cancel),
        ),
        TextButton(
          onPressed: _submit,
          child: Text(l10n.archiveCategoryAdd),
        ),
      ],
    );
  }
}

class _FileTile extends StatelessWidget {
  const _FileTile({
    required this.name,
    required this.size,
    required this.type,
    required this.onRemove,
  });

  final String name;
  final int size;
  final ArchiveFileType type;
  final VoidCallback? onRemove;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final textTheme = Theme.of(context).textTheme;
    final tint = fileTypeColor(colors, type);
    final sizeText = formatFileSize(size);

    return Container(
      padding: const EdgeInsetsDirectional.only(start: 10, end: 4),
      decoration: BoxDecoration(
        color: colors.inputBackground,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: colors.border),
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: tint.withValues(alpha: 0.16),
            ),
            child: Icon(fileTypeIcon(type), color: tint, size: 22),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textDirection: TextDirection.ltr,
                    style: textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: colors.primaryText,
                    ),
                  ),
                  if (sizeText.isNotEmpty)
                    Text(
                      sizeText,
                      style: textTheme.labelSmall?.copyWith(
                        color: colors.secondaryText,
                      ),
                    ),
                ],
              ),
            ),
          ),
          if (onRemove != null)
            IconButton(
              onPressed: onRemove,
              icon: Icon(Icons.close_rounded, color: colors.secondaryText),
            ),
        ],
      ),
    );
  }
}

/// إطار منقّط (مطابق لمنطقة الرفع في الـ mockup).
class _DashedBorderPainter extends CustomPainter {
  const _DashedBorderPainter({required this.color, required this.radius});

  final Color color;
  final double radius;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4;
    final path = Path()
      ..addRRect(
        RRect.fromRectAndRadius(
          Offset.zero & size,
          Radius.circular(radius),
        ),
      );
    for (final metric in path.computeMetrics()) {
      var distance = 0.0;
      while (distance < metric.length) {
        final end = (distance + 7).clamp(0.0, metric.length);
        canvas.drawPath(metric.extractPath(distance, end), paint);
        distance += 12;
      }
    }
  }

  @override
  bool shouldRepaint(_DashedBorderPainter oldDelegate) {
    return oldDelegate.color != color || oldDelegate.radius != radius;
  }
}
