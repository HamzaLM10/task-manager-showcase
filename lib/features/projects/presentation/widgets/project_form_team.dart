import 'package:flutter/material.dart';

import '../../../../core/error/failure_l10n.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/member_avatar.dart';
import '../../../../core/widgets/state_views.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../members/domain/entities/member.dart';
import '../../domain/entities/project.dart';

/// الفريق المسؤول: شرائح بصور المختارين (تُحذف بالضغط على ×) وزر إضافة
/// يفتح قائمة الأعضاء. [selected] يشمل مسؤولين لم يعودوا في قائمة الأعضاء
/// النشطين (مثلاً عضو عُطّل بعد تعيينه) كي لا يُحذفوا دون قصد.
class ProjectTeamPicker extends StatelessWidget {
  const ProjectTeamPicker({
    super.key,
    required this.selected,
    required this.members,
    required this.membersLoading,
    required this.membersFailure,
    required this.onRetry,
    required this.onChanged,
  });

  /// المختارون بترتيب اختيارهم.
  final List<ProjectPerson> selected;
  final List<Member> members;
  final bool membersLoading;
  final Failure? membersFailure;
  final VoidCallback onRetry;
  final ValueChanged<List<ProjectPerson>> onChanged;

  Future<void> _openPicker(BuildContext context) async {
    final result = await showModalBottomSheet<List<ProjectPerson>>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (context) => _MemberPickerSheet(
        members: members,
        initial: selected,
      ),
    );
    if (result != null) {
      onChanged(result);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = context.colors;
    final textTheme = Theme.of(context).textTheme;

    if (membersFailure != null && members.isEmpty && selected.isEmpty) {
      return Row(
        children: [
          Icon(Icons.error_outline_rounded, color: colors.danger, size: 20),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              membersFailure!.localized(l10n),
              style: textTheme.bodySmall?.copyWith(color: colors.secondaryText),
            ),
          ),
          TextButton(onPressed: onRetry, child: Text(l10n.retry)),
        ],
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (selected.isEmpty)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Text(
              l10n.projectFormNoTeamSelected,
              style: textTheme.bodySmall?.copyWith(color: colors.secondaryText),
            ),
          ),
        AnimatedSize(
          duration: const Duration(milliseconds: 180),
          alignment: Alignment.topCenter,
          child: Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final person in selected)
                _PersonChip(
                  person: person,
                  onRemove: () => onChanged([
                    for (final other in selected)
                      if (other.id != person.id) other,
                  ]),
                ),
              ActionChip(
                avatar: membersLoading && members.isEmpty
                    ? const SizedBox(
                        width: 14,
                        height: 14,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : Icon(Icons.person_add_alt_1_rounded, color: colors.primary),
                label: Text(l10n.projectFormAddMember),
                onPressed: membersLoading && members.isEmpty
                    ? null
                    : () => _openPicker(context),
                backgroundColor: colors.inputBackground,
                side: BorderSide(color: colors.accent),
                labelStyle: textTheme.labelLarge?.copyWith(
                  color: colors.primary,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _PersonChip extends StatelessWidget {
  const _PersonChip({required this.person, required this.onRemove});

  final ProjectPerson person;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final textTheme = Theme.of(context).textTheme;

    return Container(
      padding: const EdgeInsetsDirectional.only(start: 4, end: 4, top: 4, bottom: 4),
      decoration: BoxDecoration(
        color: colors.surfaceElevated.withValues(alpha: 0.6),
        borderRadius: BorderRadius.circular(26),
        border: Border.all(color: colors.border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          MemberAvatar(name: person.name, url: person.avatarUrl, size: 26),
          const SizedBox(width: 8),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 130),
            child: Text(
              person.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: textTheme.labelLarge?.copyWith(
                color: colors.primaryText,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          InkWell(
            customBorder: const CircleBorder(),
            onTap: onRemove,
            child: Padding(
              padding: const EdgeInsets.all(6),
              child: Icon(
                Icons.close_rounded,
                size: 16,
                color: colors.secondaryText,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _MemberPickerSheet extends StatefulWidget {
  const _MemberPickerSheet({required this.members, required this.initial});

  final List<Member> members;
  final List<ProjectPerson> initial;

  @override
  State<_MemberPickerSheet> createState() => _MemberPickerSheetState();
}

class _MemberPickerSheetState extends State<_MemberPickerSheet> {
  final TextEditingController _search = TextEditingController();
  late final List<ProjectPerson> _selected = [...widget.initial];
  String _query = '';

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  bool _isSelected(int id) => _selected.any((person) => person.id == id);

  void _toggle(ProjectPerson person) {
    setState(() {
      if (_isSelected(person.id)) {
        _selected.removeWhere((other) => other.id == person.id);
      } else {
        _selected.add(person);
      }
    });
  }

  /// قائمة الأعضاء النشطين، ويُضاف إليها من اختيروا سابقاً ولم يعودوا فيها.
  List<ProjectPerson> get _all {
    final people = <ProjectPerson>[
      for (final member in widget.members)
        ProjectPerson(
          id: member.id,
          name: member.name,
          avatarUrl: member.avatarUrl,
          positionName: member.position?.name,
        ),
    ];
    for (final person in widget.initial) {
      if (!people.any((other) => other.id == person.id)) {
        people.insert(0, person);
      }
    }
    return people;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = context.colors;
    final textTheme = Theme.of(context).textTheme;
    final query = _query.trim().toLowerCase();

    final people = [
      for (final person in _all)
        if (query.isEmpty ||
            person.name.toLowerCase().contains(query) ||
            (person.positionName ?? '').toLowerCase().contains(query))
          person,
    ];

    return SizedBox(
      height: MediaQuery.sizeOf(context).height * 0.78,
      child: Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      l10n.projectFormPickMembers,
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
                      l10n.projectFormMembersSelected(_selected.length),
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
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: TextField(
                controller: _search,
                onChanged: (value) => setState(() => _query = value),
                decoration: InputDecoration(
                  hintText: l10n.projectFormSearchMembers,
                  prefixIcon: const Icon(Icons.search_rounded),
                  isDense: true,
                  filled: true,
                  fillColor: colors.inputBackground,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide(color: colors.border),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide(color: colors.border),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 8),
            Expanded(
              child: people.isEmpty
                  ? EmptyStateView(
                      icon: Icons.group_off_rounded,
                      message: l10n.projectFormNoMembers,
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      itemCount: people.length,
                      itemBuilder: (context, index) {
                        final person = people[index];
                        final selected = _isSelected(person.id);
                        return ListTile(
                          onTap: () => _toggle(person),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                          leading: MemberAvatar(
                            name: person.name,
                            url: person.avatarUrl,
                            size: 38,
                          ),
                          title: Text(
                            person.name,
                            style: textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w700,
                              color: colors.primaryText,
                            ),
                          ),
                          subtitle: person.positionName == null
                              ? null
                              : Text(person.positionName!),
                          trailing: AnimatedContainer(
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
                                ? Icon(
                                    Icons.check_rounded,
                                    size: 16,
                                    color: colors.onPrimary,
                                  )
                                : null,
                          ),
                        );
                      },
                    ),
            ),
            SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
                child: SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: () => Navigator.of(context).pop(_selected),
                    style: FilledButton.styleFrom(
                      backgroundColor: colors.primary,
                      foregroundColor: colors.onPrimary,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                    child: Text(l10n.projectFormDone),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
