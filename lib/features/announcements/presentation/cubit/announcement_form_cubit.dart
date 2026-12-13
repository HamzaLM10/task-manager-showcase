import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/error/result.dart';
import '../../../members/domain/entities/member.dart';
import '../../../members/domain/entities/member_filter.dart';
import '../../../members/domain/usecases/members_use_cases.dart';
import '../../domain/entities/announcement.dart';
import '../../domain/usecases/announcements_use_cases.dart';

class AnnouncementFormState extends Equatable {
  const AnnouncementFormState({
    this.members = const [],
    this.membersLoading = true,
    this.membersFailure,
    this.isSubmitting = false,
  });

  /// الموظفون النشطون (المستلمون المحتملون).
  final List<Member> members;
  final bool membersLoading;
  final Failure? membersFailure;
  final bool isSubmitting;

  AnnouncementFormState copyWith({
    List<Member>? members,
    bool? membersLoading,
    Failure? membersFailure,
    bool clearMembersFailure = false,
    bool? isSubmitting,
  }) {
    return AnnouncementFormState(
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

/// نموذج نشر/تعديل تعميم: يجلب الموظفين النشطين ويرسل الحفظ.
class AnnouncementFormCubit extends Cubit<AnnouncementFormState> {
  AnnouncementFormCubit({
    required GetCachedMembersUseCase getCachedMembers,
    required GetMembersUseCase getMembers,
    required CreateAnnouncementUseCase createAnnouncement,
    required UpdateAnnouncementUseCase updateAnnouncement,
  })  : _getCachedMembers = getCachedMembers,
        _getMembers = getMembers,
        _createAnnouncement = createAnnouncement,
        _updateAnnouncement = updateAnnouncement,
        super(const AnnouncementFormState());

  final GetCachedMembersUseCase _getCachedMembers;
  final GetMembersUseCase _getMembers;
  final CreateAnnouncementUseCase _createAnnouncement;
  final UpdateAnnouncementUseCase _updateAnnouncement;

  /// الكاش أولاً (إن وُجد) ثم السيرفر.
  Future<void> loadMembers() async {
    emit(state.copyWith(membersLoading: true, clearMembersFailure: true));

    final cached = await _getCachedMembers();
    if (isClosed) {
      return;
    }
    if (cached != null) {
      emit(state.copyWith(members: _employees(cached.items)));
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
          membersFailure: cached == null ? failure : null,
        ),
      ),
      (members) => emit(
        state.copyWith(
          members: _employees(members),
          membersLoading: false,
          clearMembersFailure: true,
        ),
      ),
    );
  }

  List<Member> _employees(List<Member> all) {
    final list = [
      for (final member in all)
        if (member.isActive && member.role == 'employee') member,
    ];
    list.sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
    return list;
  }

  /// نشر تعميم جديد.
  Future<Result<Announcement>> publish(AnnouncementDraft draft) async {
    emit(state.copyWith(isSubmitting: true));
    final result = await _createAnnouncement(draft);
    if (!isClosed) {
      emit(state.copyWith(isSubmitting: false));
    }
    return result;
  }

  /// تعديل العنوان والنص فقط.
  Future<Result<Announcement>> update(
    int id, {
    required String title,
    required String body,
  }) async {
    emit(state.copyWith(isSubmitting: true));
    final result = await _updateAnnouncement(id, title: title, body: body);
    if (!isClosed) {
      emit(state.copyWith(isSubmitting: false));
    }
    return result;
  }
}
