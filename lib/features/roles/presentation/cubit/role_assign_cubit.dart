import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/error/failures.dart';
import '../../../members/domain/entities/member.dart';
import '../../../members/domain/usecases/members_use_cases.dart';
import '../../domain/entities/role.dart';
import '../../domain/usecases/roles_use_cases.dart';

class RoleAssignState extends Equatable {
  const RoleAssignState({
    this.loading = true,
    this.failure,
    this.members = const [],
    this.assignedIds = const {},
    this.busyIds = const {},
  });

  final bool loading;
  final Failure? failure;
  final List<Member> members;

  /// معرّفات الأعضاء المعيّنين لهذا الدور.
  final Set<int> assignedIds;

  /// أعضاء عمليتهم جارية الآن.
  final Set<int> busyIds;

  RoleAssignState copyWith({
    bool? loading,
    Failure? failure,
    bool clearFailure = false,
    List<Member>? members,
    Set<int>? assignedIds,
    Set<int>? busyIds,
  }) {
    return RoleAssignState(
      loading: loading ?? this.loading,
      failure: clearFailure ? null : failure ?? this.failure,
      members: members ?? this.members,
      assignedIds: assignedIds ?? this.assignedIds,
      busyIds: busyIds ?? this.busyIds,
    );
  }

  @override
  List<Object?> get props => [loading, failure, members, assignedIds, busyIds];
}

/// ورقة "تعيين الأعضاء للدور": حفظ فوري عند كل تبديل (كما في الموقع).
class RoleAssignCubit extends Cubit<RoleAssignState> {
  RoleAssignCubit({
    required int roleId,
    required GetMembersUseCase getMembers,
    required GetRoleAssignmentsUseCase getAssignments,
    required GetMemberAccessUseCase getAccess,
    required SetMemberRolesUseCase setRoles,
  })  : _roleId = roleId,
        _getMembers = getMembers,
        _getAssignments = getAssignments,
        _getAccess = getAccess,
        _setRoles = setRoles,
        super(const RoleAssignState());

  final int _roleId;
  final GetMembersUseCase _getMembers;
  final GetRoleAssignmentsUseCase _getAssignments;
  final GetMemberAccessUseCase _getAccess;
  final SetMemberRolesUseCase _setRoles;

  Future<void> load() async {
    emit(const RoleAssignState());
    final membersResult = await _getMembers();
    if (isClosed) {
      return;
    }
    final failure = membersResult.fold<Failure?>((f) => f, (_) => null);
    if (failure != null) {
      emit(RoleAssignState(loading: false, failure: failure));
      return;
    }
    final all = membersResult.fold<List<Member>>((_) => const [], (d) => d);
    final employees = [
      for (final m in all)
        if (m.role == 'employee' && m.isActive) m,
    ];
    final assignmentsResult = await _getAssignments([
      for (final m in employees) m.id,
    ]);
    if (isClosed) {
      return;
    }
    final assignmentsFailure =
        assignmentsResult.fold<Failure?>((f) => f, (_) => null);
    if (assignmentsFailure != null) {
      emit(RoleAssignState(loading: false, failure: assignmentsFailure));
      return;
    }
    final assignments = assignmentsResult.fold<Map<int, List<RoleRef>>>(
      (_) => const {},
      (d) => d,
    );
    emit(
      RoleAssignState(
        loading: false,
        members: employees,
        assignedIds: {
          for (final m in employees)
            if ((assignments[m.id] ?? const <RoleRef>[])
                .any((r) => r.id == _roleId))
              m.id,
        },
      ),
    );
  }

  /// يضيف العضو للدور أو يزيله منه. نجلب أدواره الحالية طازجة أولاً حتى
  /// لا نستبدل أدواراً أخرى بقائمة قديمة (الـ API يستبدل القائمة كلها).
  Future<Failure?> toggle(Member member) async {
    if (state.busyIds.contains(member.id)) {
      return null;
    }
    emit(state.copyWith(busyIds: {...state.busyIds, member.id}));

    final accessResult = await _getAccess(member.id);
    final accessFailure = accessResult.fold<Failure?>((f) => f, (_) => null);
    if (accessFailure != null) {
      return _finish(member.id, accessFailure);
    }
    final access = accessResult.fold<MemberAccess?>((_) => null, (d) => d);
    final current = <int>{for (final r in access?.roles ?? const <RoleRef>[]) r.id};
    final wasAssigned = current.contains(_roleId);
    if (wasAssigned) {
      current.remove(_roleId);
    } else {
      current.add(_roleId);
    }

    final saveResult = await _setRoles(member.id, current.toList());
    final saveFailure = saveResult.fold<Failure?>((f) => f, (_) => null);
    if (saveFailure != null) {
      return _finish(member.id, saveFailure);
    }
    if (isClosed) {
      return null;
    }
    final assigned = {...state.assignedIds};
    if (wasAssigned) {
      assigned.remove(member.id);
    } else {
      assigned.add(member.id);
    }
    emit(
      state.copyWith(
        assignedIds: assigned,
        busyIds: {...state.busyIds}..remove(member.id),
      ),
    );
    return null;
  }

  Failure? _finish(int memberId, Failure failure) {
    if (!isClosed) {
      emit(state.copyWith(busyIds: {...state.busyIds}..remove(memberId)));
    }
    return failure;
  }
}
