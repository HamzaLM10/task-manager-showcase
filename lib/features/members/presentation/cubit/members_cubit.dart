import 'dart:async';

import '../../../../core/error/failures.dart';
import '../../../../core/error/result.dart';
import '../../domain/entities/cached_list.dart';
import '../../domain/entities/member.dart';
import '../../domain/entities/member_filter.dart';
import '../../domain/usecases/members_use_cases.dart';
import 'items_cubit.dart';

class MembersCubit extends ItemsCubit<Member> {
  MembersCubit({
    required GetCachedMembersUseCase getCached,
    required GetMembersUseCase getMembers,
    required SetMemberPositionUseCase setPosition,
    required SetMemberActiveUseCase setActive,
    required DeleteMemberUseCase deleteMember,
  })  : _getCached = getCached,
        _getMembers = getMembers,
        _setPosition = setPosition,
        _setActive = setActive,
        _deleteMember = deleteMember;

  final GetCachedMembersUseCase _getCached;
  final GetMembersUseCase _getMembers;
  final SetMemberPositionUseCase _setPosition;
  final SetMemberActiveUseCase _setActive;
  final DeleteMemberUseCase _deleteMember;

  MemberFilter _filter = const MemberFilter();
  String _query = '';

  MemberFilter get filter => _filter;

  @override
  Future<CachedList<Member>?> readCache() => _getCached();

  @override
  Future<Result<List<Member>>> fetchRemote() {
    return _getMembers(search: _query, filter: _filter);
  }

  Future<void> setQuery(String query) {
    final trimmed = query.trim();
    if (trimmed == _query) {
      return Future<void>.value();
    }
    _query = trimmed;
    return fetch();
  }

  Future<void> setFilter(MemberFilter filter) {
    if (filter == _filter) {
      return Future<void>.value();
    }
    _filter = filter;
    return fetch();
  }

  /// تغيير المسمى. null يزيل المسمى. يُرجع الفشل أو null عند النجاح.
  Future<Failure?> changePosition(Member member, int? positionId) async {
    final result = await _setPosition(
      userId: member.id,
      positionId: positionId,
    );
    return _applyUpdated(result);
  }

  Future<Failure?> setActive(Member member, bool isActive) async {
    final result = await _setActive(userId: member.id, isActive: isActive);
    return _applyUpdated(result);
  }

  Future<Failure?> remove(Member member) async {
    final result = await _deleteMember(member.id);
    return result.fold<Failure?>(
      (failure) => failure,
      (_) {
        updateItems(
          (items) => [
            for (final item in items)
              if (item.id != member.id) item,
          ],
        );
        unawaited(refresh());
        return null;
      },
    );
  }

  Failure? _applyUpdated(Result<Member> result) {
    return result.fold<Failure?>(
      (failure) => failure,
      (updated) {
        updateItems(
          (items) => [
            for (final item in items) item.id == updated.id ? updated : item,
          ],
        );
        // إعادة الجلب تضبط الفلتر الحالي وتحدّث الكاش.
        unawaited(refresh());
        return null;
      },
    );
  }
}
