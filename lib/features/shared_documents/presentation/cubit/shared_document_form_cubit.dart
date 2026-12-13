import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/error/result.dart';
import '../../../members/domain/entities/member.dart';
import '../../../members/domain/entities/member_filter.dart';
import '../../../members/domain/usecases/members_use_cases.dart';
import '../../domain/entities/shared_document.dart';
import '../../domain/usecases/shared_documents_use_cases.dart';

class SharedDocumentFormState extends Equatable {
  const SharedDocumentFormState({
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

  SharedDocumentFormState copyWith({
    List<Member>? members,
    bool? membersLoading,
    Failure? membersFailure,
    bool clearMembersFailure = false,
    bool? isSubmitting,
  }) {
    return SharedDocumentFormState(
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

/// نموذج رفع/تعديل مستند مشترك: يجلب الموظفين النشطين ويرسل الحفظ.
class SharedDocumentFormCubit extends Cubit<SharedDocumentFormState> {
  SharedDocumentFormCubit({
    required GetCachedMembersUseCase getCachedMembers,
    required GetMembersUseCase getMembers,
    required CreateSharedDocumentUseCase createDocument,
    required UpdateSharedDocumentUseCase updateDocument,
  })  : _getCachedMembers = getCachedMembers,
        _getMembers = getMembers,
        _createDocument = createDocument,
        _updateDocument = updateDocument,
        super(const SharedDocumentFormState());

  final GetCachedMembersUseCase _getCachedMembers;
  final GetMembersUseCase _getMembers;
  final CreateSharedDocumentUseCase _createDocument;
  final UpdateSharedDocumentUseCase _updateDocument;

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

  Future<Result<SharedDocument>> publish(SharedDocumentDraft draft) async {
    emit(state.copyWith(isSubmitting: true));
    final result = await _createDocument(draft);
    if (!isClosed) {
      emit(state.copyWith(isSubmitting: false));
    }
    return result;
  }

  Future<Result<SharedDocument>> update(
    int id,
    SharedDocumentDraft draft,
  ) async {
    emit(state.copyWith(isSubmitting: true));
    final result = await _updateDocument(id, draft);
    if (!isClosed) {
      emit(state.copyWith(isSubmitting: false));
    }
    return result;
  }
}
