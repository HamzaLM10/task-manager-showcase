import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/events/data_change_bus.dart';
import '../../../members/domain/entities/member.dart';
import '../../../members/domain/usecases/members_use_cases.dart';
import '../../domain/entities/role.dart';
import '../../domain/usecases/roles_use_cases.dart';
import 'role_details_state.dart';

class RoleDetailsCubit extends Cubit<RoleDetailsState> {
  RoleDetailsCubit({
    required int roleId,
    required GetRolesUseCase getRoles,
    required GetCachedPermissionCatalogUseCase getCachedCatalog,
    required GetPermissionCatalogUseCase getCatalog,
    required GetMembersUseCase getMembers,
    required GetRoleAssignmentsUseCase getAssignments,
    required DeleteRoleUseCase deleteRole,
    required DataChangeBus changes,
  })  : _roleId = roleId,
        _getRoles = getRoles,
        _getCachedCatalog = getCachedCatalog,
        _getCatalog = getCatalog,
        _getMembers = getMembers,
        _getAssignments = getAssignments,
        _deleteRole = deleteRole,
        super(const RoleDetailsLoading()) {
    _subscription = changes.stream.listen((change) {
      if (change == DataChange.roles && !_deleting && state is! RoleDetailsLoading) {
        unawaited(load());
      }
    });
  }

  final int _roleId;
  final GetRolesUseCase _getRoles;
  final GetCachedPermissionCatalogUseCase _getCachedCatalog;
  final GetPermissionCatalogUseCase _getCatalog;
  final GetMembersUseCase _getMembers;
  final GetRoleAssignmentsUseCase _getAssignments;
  final DeleteRoleUseCase _deleteRole;
  late final StreamSubscription<DataChange> _subscription;

  bool _deleting = false;
  int _loadId = 0;

  Future<void> load() async {
    final loadId = ++_loadId;
    final previous = state;

    final rolesResult = await _getRoles();
    if (isClosed || loadId != _loadId) {
      return;
    }
    final failure = rolesResult.fold<Failure?>((f) => f, (_) => null);
    if (failure != null) {
      if (previous is! RoleDetailsLoaded) {
        emit(RoleDetailsFailed(failure));
      }
      return;
    }
    final roles = rolesResult.fold<List<Role>>((_) => const [], (data) => data);
    Role? role;
    for (final item in roles) {
      if (item.id == _roleId) {
        role = item;
      }
    }
    if (role == null) {
      emit(const RoleDetailsFailed(NotFoundFailure()));
      return;
    }

    var catalog = await _getCachedCatalog();
    final catalogResult = await _getCatalog();
    if (isClosed || loadId != _loadId) {
      return;
    }
    catalogResult.fold<void>((_) {}, (fresh) => catalog = fresh);

    emit(
      RoleDetailsLoaded(
        role: role,
        roles: roles,
        catalog: catalog,
        members: previous is RoleDetailsLoaded ? previous.members : null,
      ),
    );
    await _loadMembers(loadId);
  }

  /// لا يوجد endpoint يعيد أعضاء دور: نجلب الموظفين ثم أدوار كل منهم.
  Future<void> _loadMembers(int loadId) async {
    final membersResult = await _getMembers();
    if (isClosed || loadId != _loadId) {
      return;
    }
    final members = membersResult.fold<List<Member>>((_) => const [], (d) => d);
    final employees = [
      for (final m in members)
        if (m.role == 'employee') m,
    ];
    final assignmentsResult = await _getAssignments([
      for (final m in employees) m.id,
    ]);
    if (isClosed || loadId != _loadId) {
      return;
    }
    final assignments = assignmentsResult.fold<Map<int, List<RoleRef>>>(
      (_) => const {},
      (data) => data,
    );
    final assigned = [
      for (final m in employees)
        if ((assignments[m.id] ?? const <RoleRef>[]).any((r) => r.id == _roleId))
          m,
    ];
    final current = state;
    if (current is RoleDetailsLoaded) {
      emit(current.copyWith(members: assigned));
    }
  }

  /// حذف الدور. يُرجع الفشل أو null عند النجاح.
  Future<Failure?> delete() async {
    _deleting = true;
    final result = await _deleteRole(_roleId);
    final failure = result.fold<Failure?>((f) => f, (_) => null);
    if (failure != null) {
      _deleting = false;
    }
    return failure;
  }

  @override
  Future<void> close() async {
    await _subscription.cancel();
    return super.close();
  }
}
