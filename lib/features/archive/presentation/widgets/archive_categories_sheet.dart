import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/error/failure_l10n.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_dimens.dart';
import '../../../../core/widgets/app_feedback.dart';
import '../../../../core/widgets/state_views.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../members/presentation/cubit/items_state.dart';
import '../../domain/entities/archive_category.dart';
import '../cubit/archive_categories_cubit.dart';

/// ورقة إدارة التصنيفات: عرض وإضافة وإعادة تسمية وحذف. الحذف يرفضه السيرفر
/// (422) إن بقي في التصنيف مستندات، فنعرض رسالة واضحة بدل الخطأ العام.
Future<void> showArchiveCategoriesSheet(
  BuildContext context, {
  required ArchiveCategoriesCubit cubit,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    backgroundColor: context.colors.background,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.sheet)),
    ),
    builder: (_) => BlocProvider<ArchiveCategoriesCubit>.value(
      value: cubit,
      child: const _CategoriesBody(),
    ),
  );
}

class _CategoriesBody extends StatefulWidget {
  const _CategoriesBody();

  @override
  State<_CategoriesBody> createState() => _CategoriesBodyState();
}

class _CategoriesBodyState extends State<_CategoriesBody> {
  final TextEditingController _name = TextEditingController();
  int? _editingId;
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  void _startEdit(ArchiveCategory category) {
    setState(() {
      _editingId = category.id;
      _name.text = category.name;
      _error = null;
    });
  }

  void _cancelEdit() {
    setState(() {
      _editingId = null;
      _name.clear();
      _error = null;
    });
  }

  Future<void> _submit() async {
    final l10n = AppLocalizations.of(context)!;
    final name = _name.text.trim();
    if (_busy) {
      return;
    }
    if (name.isEmpty) {
      setState(() => _error = l10n.fieldRequired);
      return;
    }
    final cubit = context.read<ArchiveCategoriesCubit>();
    final editingId = _editingId;
    setState(() {
      _busy = true;
      _error = null;
    });
    final failure = editingId == null
        ? await cubit.create(name)
        : await cubit.rename(editingId, name);
    if (!mounted) {
      return;
    }
    setState(() {
      _busy = false;
      if (failure == null) {
        _editingId = null;
        _name.clear();
      } else {
        _error = failure.localized(l10n);
      }
    });
  }

  Future<void> _delete(ArchiveCategory category) async {
    final l10n = AppLocalizations.of(context)!;
    final cubit = context.read<ArchiveCategoriesCubit>();
    final confirmed = await confirmDialog(
      context,
      title: l10n.archiveCategoryDeleteTitle,
      body: l10n.archiveCategoryDeleteBody(category.name),
      confirmLabel: l10n.delete,
      destructive: true,
    );
    if (!confirmed || !mounted) {
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    final failure = await cubit.delete(category.id);
    if (!mounted) {
      return;
    }
    setState(() {
      _busy = false;
      if (failure != null) {
        // 422 = ما زال فيه مستندات.
        _error = failure is ValidationFailure
            ? l10n.archiveCategoryDeleteBlocked
            : failure.localized(l10n);
      } else if (_editingId == category.id) {
        _editingId = null;
        _name.clear();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = context.colors;
    final textTheme = Theme.of(context).textTheme;
    final insets = MediaQuery.of(context).viewInsets.bottom;
    final state = context.watch<ArchiveCategoriesCubit>().state;

    return SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          AppSpacing.screen,
          4,
          AppSpacing.screen,
          AppSpacing.screen + insets,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.archiveCategoriesTitle,
              style: textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w800,
                color: colors.primaryText,
              ),
            ),
            const SizedBox(height: 14),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: TextField(
                    controller: _name,
                    maxLength: 100,
                    textInputAction: TextInputAction.done,
                    onSubmitted: (_) => _submit(),
                    decoration: InputDecoration(
                      labelText: l10n.archiveCategoryNameLabel,
                      counterText: '',
                      prefixIcon: Icon(
                        _editingId == null
                            ? Icons.create_new_folder_rounded
                            : Icons.edit_rounded,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                SizedBox(
                  height: 52,
                  child: FilledButton(
                    style: FilledButton.styleFrom(
                      minimumSize: const Size(64, 52),
                    ),
                    onPressed: _busy ? null : _submit,
                    child: _busy
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : Text(
                            _editingId == null ? l10n.archiveCategoryAdd : l10n.save,
                          ),
                  ),
                ),
                if (_editingId != null) ...[
                  const SizedBox(width: 4),
                  IconButton(
                    onPressed: _busy ? null : _cancelEdit,
                    icon: const Icon(Icons.close_rounded),
                  ),
                ],
              ],
            ),
            if (_error != null) ...[
              const SizedBox(height: 6),
              Text(
                _error!,
                style: textTheme.bodySmall?.copyWith(color: colors.danger),
              ),
            ],
            const SizedBox(height: 12),
            Flexible(
              child: switch (state) {
                ItemsLoading<ArchiveCategory>() => const Padding(
                    padding: EdgeInsets.symmetric(vertical: 24),
                    child: Center(child: CircularProgressIndicator()),
                  ),
                ItemsFailed<ArchiveCategory>(:final failure) =>
                  SingleChildScrollView(
                    child: ErrorRetryView(
                      failure: failure,
                      onRetry: () =>
                          context.read<ArchiveCategoriesCubit>().load(),
                    ),
                  ),
                ItemsLoaded<ArchiveCategory>(:final items) => items.isEmpty
                    ? Padding(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        child: EmptyStateView(
                          icon: Icons.folder_open_rounded,
                          message: l10n.archiveCategoriesEmpty,
                        ),
                      )
                    : ListView.separated(
                        shrinkWrap: true,
                        itemCount: items.length,
                        separatorBuilder: (_, __) =>
                            Divider(height: 1, color: colors.divider),
                        itemBuilder: (context, index) => _CategoryRow(
                          category: items[index],
                          busy: _busy,
                          onEdit: () => _startEdit(items[index]),
                          onDelete: () => _delete(items[index]),
                        ),
                      ),
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _CategoryRow extends StatelessWidget {
  const _CategoryRow({
    required this.category,
    required this.busy,
    required this.onEdit,
    required this.onDelete,
  });

  final ArchiveCategory category;
  final bool busy;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = context.colors;
    final textTheme = Theme.of(context).textTheme;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Icon(Icons.folder_rounded, color: colors.primary),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              category.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w800,
                color: colors.primaryText,
              ),
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: colors.surfaceElevated.withValues(alpha: 0.6),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              l10n.archiveCount(category.documentsCount),
              style: textTheme.labelSmall?.copyWith(
                fontWeight: FontWeight.w800,
                color: colors.primaryText,
              ),
            ),
          ),
          IconButton(
            onPressed: busy ? null : onEdit,
            icon: Icon(Icons.edit_rounded, color: colors.primary, size: 20),
          ),
          IconButton(
            onPressed: busy ? null : onDelete,
            icon: Icon(Icons.delete_outline_rounded,
                color: colors.danger, size: 22),
          ),
        ],
      ),
    );
  }
}
