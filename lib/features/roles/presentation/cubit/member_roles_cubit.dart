import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/error/failures.dart';
import '../../domain/entities/role.dart';
import '../../domain/usecases/roles_use_cases.dart';

class MemberRolesState extends Equatable {
  const MemberRolesState({
    this.loading = true,
    this.failure,
    this.roles = const [],
    this.selected = const {},
    this.initial = const {},
    this.saving = false,
  });

  final bool loading;
  final Failure? failure;
  final List<Role> roles;
  final Set<int> selected;
  final Set<int> initial;
  final bool saving;

  bool get dirty =>
      selected.length != initial.length || !selected.containsAll(initial);

  MemberRolesState copyWith({
    bool? loading,
    Failure? failure,
    bool clearFailure = false,
    List<Role>? roles,
    Set<int>? selected,
    Set<int>? initial,
    bool? saving,
  }) {
    return MemberRolesState(
      loading: loading ?? this.loading,
      failure: clearFailure ? null : failure ?? this.failure,
      roles: roles ?? this.roles,
      selected: selected ?? this.selected,
      initial: initial ?? this.initial,
      saving: saving ?? this.saving,
    );
  }

  @override
  List<Object?> get props => [loading, failure, roles, selected, initial, saving];
}

/// ورقة "أدوار العضو": اختيار متعدد ثم حفظ (PUT /users/{id}/roles).
class MemberRolesCubit extends Cubit<MemberRolesState> {
  MemberRolesCubit({
    required int userId,
    required GetRolesUseCase getRoles,
    required GetMemberAccessUseCase getAccess,
    required SetMemberRolesUseCase setRoles,
  })  : _userId = userId,
        _getRoles = getRoles,
        _getAccess = getAccess,
        _setRoles = setRoles,
        super(const MemberRolesState());

  final int _userId;
  final GetRolesUseCase _getRoles;
  final GetMemberAccessUseCase _getAccess;
  final SetMemberRolesUseCase _setRoles;

  Future<void> load() async {
    emit(const MemberRolesState());
    final rolesResult = await _getRoles();
    final accessResult = await _getAccess(_userId);
    if (isClosed) {
      return;
    }
    final failure = rolesResult.fold<Failure?>((f) => f, (_) => null) ??
        accessResult.fold<Failure?>((f) => f, (_) => null);
    if (failure != null) {
      emit(MemberRolesState(loading: false, failure: failure));
      return;
    }
    final roles = rolesResult.fold<List<Role>>((_) => const [], (d) => d);
    final access = accessResult.fold<MemberAccess?>((_) => null, (d) => d);
    final ids = {for (final r in access?.roles ?? const <RoleRef>[]) r.id};
    emit(
      MemberRolesState(
        loading: false,
        roles: roles,
        selected: ids,
        initial: ids,
      ),
    );
  }

  void toggle(int roleId) {
    final next = {...state.selected};
    if (!next.remove(roleId)) {
      next.add(roleId);
    }
    emit(state.copyWith(selected: next));
  }

  /// يُرجع الفشل أو null عند النجاح.
  Future<Failure?> save() async {
    emit(state.copyWith(saving: true));
    final result = await _setRoles(_userId, state.selected.toList());
    final failure = result.fold<Failure?>((f) => f, (_) => null);
    if (!isClosed) {
      emit(
        state.copyWith(
          saving: false,
          initial: failure == null ? {...state.selected} : state.initial,
        ),
      );
    }
    return failure;
  }
}
