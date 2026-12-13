import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/error/failures.dart';
import '../../../members/domain/entities/member.dart';
import '../../../members/domain/entities/member_filter.dart';
import '../../../members/domain/usecases/members_use_cases.dart';

class AssignableMembersState extends Equatable {
  const AssignableMembersState({
    this.members = const [],
    this.isLoading = true,
    this.failure,
  });

  final List<Member> members;
  final bool isLoading;
  final Failure? failure;

  @override
  List<Object?> get props => [members, isLoading, failure];
}

/// الموظفون النشطون (دور employee) للإسناد وفلتر الموظف. الأعضاء من
/// feature الأعضاء، فلا نكرر استدعاءهم.
class AssignableMembersCubit extends Cubit<AssignableMembersState> {
  AssignableMembersCubit({required GetMembersUseCase getMembers})
      : _getMembers = getMembers,
        super(const AssignableMembersState());

  final GetMembersUseCase _getMembers;

  Future<void> load() async {
    emit(const AssignableMembersState());
    final result = await _getMembers(
      filter: const MemberFilter(role: 'employee', isActive: true),
    );
    if (isClosed) {
      return;
    }
    result.fold(
      (failure) => emit(
        AssignableMembersState(isLoading: false, failure: failure),
      ),
      (members) {
        final sorted = [...members]
          ..sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
        emit(AssignableMembersState(members: sorted, isLoading: false));
      },
    );
  }
}
