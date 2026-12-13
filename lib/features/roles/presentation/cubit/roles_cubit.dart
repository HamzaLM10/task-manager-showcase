import 'dart:async';

import '../../../../core/error/failures.dart';
import '../../../../core/error/result.dart';
import '../../../../core/events/data_change_bus.dart';
import '../../../members/domain/entities/cached_list.dart';
import '../../../members/presentation/cubit/items_cubit.dart';
import '../../../members/presentation/cubit/items_state.dart';
import '../../domain/entities/role.dart';
import '../../domain/usecases/roles_use_cases.dart';

/// قائمة الأدوار (الشجرة). يعيد استعمال أساس القوائم المشترك (كاش أولاً ثم
/// تحديث، وبقاء البيانات القديمة عند فشل التحديث).
class RolesCubit extends ItemsCubit<Role> {
  RolesCubit({
    required GetCachedRolesUseCase getCached,
    required GetRolesUseCase getRoles,
    required DeleteRoleUseCase deleteRole,
    required DataChangeBus changes,
  })  : _getCached = getCached,
        _getRoles = getRoles,
        _deleteRole = deleteRole {
    _subscription = changes.stream.listen((change) {
      if (change == DataChange.roles && state is! ItemsLoading<Role>) {
        unawaited(fetch());
      }
    });
  }

  final GetCachedRolesUseCase _getCached;
  final GetRolesUseCase _getRoles;
  final DeleteRoleUseCase _deleteRole;
  late final StreamSubscription<DataChange> _subscription;

  @override
  Future<CachedList<Role>?> readCache() => _getCached();

  @override
  Future<Result<List<Role>>> fetchRemote() => _getRoles();

  /// حذف دور. يُرجع الفشل أو null عند النجاح.
  Future<Failure?> remove(Role role) async {
    final result = await _deleteRole(role.id);
    return result.fold<Failure?>((failure) => failure, (_) => null);
  }

  @override
  Future<void> close() async {
    await _subscription.cancel();
    return super.close();
  }
}
