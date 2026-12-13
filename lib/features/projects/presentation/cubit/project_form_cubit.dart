import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/error/result.dart';
import '../../../members/domain/entities/member.dart';
import '../../../members/domain/entities/member_filter.dart';
import '../../../members/domain/usecases/members_use_cases.dart';
import '../../domain/entities/project.dart';
import '../../domain/entities/project_draft.dart';
import '../../domain/usecases/projects_use_cases.dart';

class ProjectFormState extends Equatable {
  const ProjectFormState({
    this.members = const [],
    this.membersLoading = true,
    this.membersFailure,
    this.isSubmitting = false,
  });

  /// الأعضاء النشطون القابلون للتعيين.
  final List<Member> members;
  final bool membersLoading;
  final Failure? membersFailure;
  final bool isSubmitting;

  ProjectFormState copyWith({
    List<Member>? members,
    bool? membersLoading,
    Failure? membersFailure,
    bool clearMembersFailure = false,
    bool? isSubmitting,
  }) {
    return ProjectFormState(
      members: members ?? this.members,
      membersLoading: membersLoading ?? this.membersLoading,
      membersFailure: clearMembersFailure
          ? null
          : (membersFailure ?? this.membersFailure),
      isSubmitting: isSubmitting ?? this.isSubmitting,
    );
  }

  @override
  List<Object?> get props =>
      [members, membersLoading, membersFailure, isSubmitting];
}

/// نموذج إنشاء/تعديل مشروع: يجلب الأعضاء الذين يمكن تعيينهم، ويرسل الحفظ.
/// بقية حالة النموذج (الحقول) تعيش في الصفحة لأنها حالة واجهة بحتة.
class ProjectFormCubit extends Cubit<ProjectFormState> {
  ProjectFormCubit({
    required GetCachedMembersUseCase getCachedMembers,
    required GetMembersUseCase getMembers,
    required CreateProjectUseCase createProject,
    required UpdateProjectUseCase updateProject,
  })  : _getCachedMembers = getCachedMembers,
        _getMembers = getMembers,
        _createProject = createProject,
        _updateProject = updateProject,
        super(const ProjectFormState());

  final GetCachedMembersUseCase _getCachedMembers;
  final GetMembersUseCase _getMembers;
  final CreateProjectUseCase _createProject;
  final UpdateProjectUseCase _updateProject;

  /// الكاش أولاً (إن وُجد) ثم السيرفر.
  Future<void> loadMembers() async {
    emit(state.copyWith(membersLoading: true, clearMembersFailure: true));

    final cached = await _getCachedMembers();
    if (isClosed) {
      return;
    }
    if (cached != null) {
      emit(state.copyWith(members: _assignable(cached.items)));
    }

    final result = await _getMembers(
      filter: const MemberFilter(isActive: true),
    );
    if (isClosed) {
      return;
    }
    result.fold(
      (failure) => emit(
        state.copyWith(
          membersLoading: false,
          // لو عندنا كاش نبقيه ولا نُظهر خطأً.
          membersFailure: cached == null ? failure : null,
        ),
      ),
      (members) => emit(
        state.copyWith(
          members: _assignable(members),
          membersLoading: false,
          clearMembersFailure: true,
        ),
      ),
    );
  }

  List<Member> _assignable(List<Member> all) {
    final active = [
      for (final member in all)
        // المعيَّنون على المشاريع موظفون نشطون فقط؛ السيرفر يرفض المدراء.
        if (member.isActive && member.role == 'employee') member,
    ];
    active.sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
    return active;
  }

  /// يحفظ المشروع: إنشاء إن كان [projectId] null، وإلا تعديل.
  Future<Result<Project>> submit(ProjectDraft draft, {int? projectId}) async {
    emit(state.copyWith(isSubmitting: true));
    final result = projectId == null
        ? await _createProject(draft)
        : await _updateProject(projectId, draft);
    if (!isClosed) {
      emit(state.copyWith(isSubmitting: false));
    }
    return result;
  }
}
