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
import '../../../projects/presentation/widgets/project_form_section.dart';
import '../../../projects/presentation/widgets/project_form_team.dart';
import '../../domain/entities/shared_document.dart';
import '../cubit/shared_document_form_cubit.dart';
import '../widgets/shared_document_card.dart';
import '../widgets/shared_document_visuals.dart';

const int _maxFileBytes = 10 * 1024 * 1024;

/// وسائط النموذج: [document] غير null = تعديل (بدون استبدال الملف).
class SharedDocumentFormArgs {
  const SharedDocumentFormArgs({this.document});

  final SharedDocument? document;
}

/// نموذج رفع/تعديل مستند مشترك: صفحة كاملة على الـ root navigator. تُغلق
/// بـ pop(SharedDocument) عند نجاح الحفظ.
class SharedDocumentFormPage extends StatelessWidget {
  const SharedDocumentFormPage({super.key, required this.args});

  final SharedDocumentFormArgs args;

  @override
  Widget build(BuildContext context) {
    return BlocProvider<SharedDocumentFormCubit>(
      create: (_) => getIt<SharedDocumentFormCubit>()..loadMembers(),
      child: _FormView(args: args),
    );
  }
}

class _FormView extends StatefulWidget {
  const _FormView({required this.args});

  final SharedDocumentFormArgs args;

  @override
  State<_FormView> createState() => _FormViewState();
}

class _FormViewState extends State<_FormView> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _title;
  late final TextEditingController _description;
  late SharedDocumentAudience _audience;
  late List<ProjectPerson> _team;
  PickedAttachment? _file;
  late final String _initialSignature;
  bool _showTeamError = false;
  bool _showFileError = false;
  bool _allowPop = false;

  SharedDocument? get _existing => widget.args.document;
  bool get _isEdit => _existing != null;

  @override
  void initState() {
    super.initState();
    final existing = _existing;
    _title = TextEditingController(text: existing?.title ?? '');
    _description = TextEditingController(text: existing?.description ?? '');
    _audience = existing?.audience ?? SharedDocumentAudience.all;
    _team = List.of(existing?.recipients ?? const <ProjectPerson>[]);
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
        _audience.apiValue,
        (_team.map((p) => p.id).toList()..sort()).join(','),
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

  Future<void> _submit() async {
    final l10n = AppLocalizations.of(context)!;
    final formOk = _formKey.currentState?.validate() ?? false;
    final needsFile = !_isEdit && _file == null;
    final needsTeam = _audience == SharedDocumentAudience.selected &&
        _team.isEmpty;
    if (needsFile || needsTeam) {
      setState(() {
        _showFileError = needsFile;
        _showTeamError = needsTeam;
      });
    }
    if (!formOk || needsFile || needsTeam) {
      return;
    }

    final cubit = context.read<SharedDocumentFormCubit>();
    final file = _file;
    final draft = SharedDocumentDraft(
      title: _title.text.trim(),
      description: _description.text.trim(),
      audience: _audience,
      filePath: file?.path,
      fileName: file?.name,
      employeeIds: [for (final p in _team) p.id],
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
          _isEdit ? l10n.sharedDocUpdated : l10n.sharedDocPublished,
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
    final state = context.watch<SharedDocumentFormCubit>().state;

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
                                ? l10n.sharedDocFormEditTitle
                                : l10n.sharedDocFormNewTitle,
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
                          _preview(context),
                          const SizedBox(height: AppSpacing.card),
                          ProjectFormSection(
                            step: 1,
                            title: l10n.sharedDocStepTitle,
                            child: TextFormField(
                              controller: _title,
                              maxLength: 150,
                              textInputAction: TextInputAction.next,
                              decoration: InputDecoration(
                                labelText: l10n.sharedDocTitleLabel,
                                hintText: l10n.sharedDocTitleHint,
                                prefixIcon:
                                    const Icon(Icons.title_rounded),
                              ),
                              validator: (value) {
                                final text = value?.trim() ?? '';
                                if (text.isEmpty) {
                                  return l10n.sharedDocTitleRequired;
                                }
                                if (text.length > 150) {
                                  return l10n.announcementTitleTooLong;
                                }
                                return null;
                              },
                            ),
                          ),
                          const SizedBox(height: AppSpacing.card),
                          ProjectFormSection(
                            step: 2,
                            title: l10n.sharedDocStepFile,
                            child: _fileSection(context),
                          ),
                          const SizedBox(height: AppSpacing.card),
                          ProjectFormSection(
                            step: 3,
                            title: l10n.sharedDocStepDescription,
                            child: TextFormField(
                              controller: _description,
                              minLines: 4,
                              maxLines: 10,
                              maxLength: 5000,
                              textCapitalization:
                                  TextCapitalization.sentences,
                              decoration: InputDecoration(
                                hintText: l10n.sharedDocDescriptionHint,
                                alignLabelWithHint: true,
                              ),
                            ),
                          ),
                          const SizedBox(height: AppSpacing.card),
                          ProjectFormSection(
                            step: 4,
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
                  _isEdit ? l10n.sharedDocSave : l10n.sharedDocPublish,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// معاينة حيّة بالبطاقة نفسها.
  Widget _preview(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final existing = _existing;
    final title = _title.text.trim();
    final file = _file;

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
          child: SharedDocumentCard(
            document: SharedDocument(
              id: existing?.id ?? 0,
              title: title.isEmpty ? l10n.sharedDocPreviewFallback : title,
              fileName: file?.name ?? existing?.fileName ?? '—',
              mimeType: file == null ? existing?.mimeType ?? '' : '',
              sizeBytes: file?.size ?? existing?.sizeBytes ?? 0,
              audience: _audience,
              recipients: _team,
              publishedAt: existing?.publishedAt ?? DateTime.now(),
            ),
            onTap: null,
          ),
        ),
      ],
    );
  }

  Widget _fileSection(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = context.colors;
    final textTheme = Theme.of(context).textTheme;
    final existing = _existing;

    // التعديل: الملف يُعرض للقراءة فقط (الـ API لا يستبدله).
    if (existing != null) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _FileTile(
            name: existing.fileName,
            size: existing.sizeBytes,
            category: existing.category,
            onRemove: null,
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Icon(Icons.lock_outline_rounded,
                  size: 18, color: colors.secondaryText),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  l10n.sharedDocFileLocked,
                  style: textTheme.bodySmall?.copyWith(
                    color: colors.secondaryText,
                  ),
                ),
              ),
            ],
          ),
        ],
      );
    }

    final file = _file;
    if (file != null) {
      final category = SharedDocument(
        id: 0,
        title: '',
        fileName: file.name,
        mimeType: '',
        sizeBytes: file.size,
        audience: SharedDocumentAudience.all,
      ).category;
      return _FileTile(
        name: file.name,
        size: file.size,
        category: category,
        onRemove: () => setState(() => _file = null),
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
                padding: const EdgeInsets.symmetric(
                  vertical: 24,
                  horizontal: 16,
                ),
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
                        l10n.sharedDocPickFile,
                        textAlign: TextAlign.center,
                        style: textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w800,
                          color: colors.primaryText,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        l10n.sharedDocFileHint,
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
            l10n.sharedDocFileRequired,
            style: textTheme.bodySmall?.copyWith(color: colors.danger),
          ),
        ],
      ],
    );
  }

  Widget _audienceSection(BuildContext context, SharedDocumentFormState state) {
    final l10n = AppLocalizations.of(context)!;
    final colors = context.colors;
    final textTheme = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _AudienceOption(
          icon: Icons.groups_rounded,
          title: l10n.announcementAudienceAll,
          subtitle: l10n.announcementAudienceAllHint,
          selected: _audience == SharedDocumentAudience.all,
          onTap: () => setState(() {
            _audience = SharedDocumentAudience.all;
            _showTeamError = false;
          }),
        ),
        const SizedBox(height: 10),
        _AudienceOption(
          icon: Icons.group_rounded,
          title: l10n.announcementAudienceSelected,
          subtitle: l10n.announcementAudienceSelectedHint,
          selected: _audience == SharedDocumentAudience.selected,
          onTap: () => setState(
            () => _audience = SharedDocumentAudience.selected,
          ),
        ),
        if (_audience == SharedDocumentAudience.selected) ...[
          const SizedBox(height: 14),
          ProjectTeamPicker(
            selected: _team,
            members: state.members,
            membersLoading: state.membersLoading,
            membersFailure: state.membersFailure,
            onRetry: () => context.read<SharedDocumentFormCubit>().loadMembers(),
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
      ],
    );
  }
}

class _FileTile extends StatelessWidget {
  const _FileTile({
    required this.name,
    required this.size,
    required this.category,
    required this.onRemove,
  });

  final String name;
  final int size;
  final SharedDocumentCategory category;
  final VoidCallback? onRemove;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final textTheme = Theme.of(context).textTheme;
    final tint = categoryColor(colors, category);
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
            child: Icon(categoryIcon(category), color: tint, size: 22),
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
