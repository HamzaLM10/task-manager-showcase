import '../../../../core/error/result.dart';
import '../../domain/entities/cached_list.dart';
import '../../domain/entities/member.dart';
import '../../domain/entities/member_filter.dart';
import '../../domain/repositories/members_repository.dart';
import '../datasources/members_local_data_source.dart';
import '../datasources/members_remote_data_source.dart';
import '../mappers/members_mappers.dart';

class MembersRepositoryImpl implements MembersRepository {
  const MembersRepositoryImpl({
    required MembersRemoteDataSource remote,
    required MembersLocalDataSource local,
  })  : _remote = remote,
        _local = local;

  final MembersRemoteDataSource _remote;
  final MembersLocalDataSource _local;

  @override
  Future<CachedList<Member>?> getCachedMembers() async {
    try {
      final cached = await _local.read(MembersLocalDataSource.usersKey);
      if (cached == null) {
        return null;
      }
      return CachedList(
        [for (final json in cached.rows) parseMember(json)],
        cached.cachedAt,
      );
    } catch (_) {
      // كاش تالف: نتعامل معه كأنه غير موجود.
      return null;
    }
  }

  @override
  Future<Result<List<Member>>> getMembers({
    String? search,
    MemberFilter filter = const MemberFilter(),
  }) {
    return guardResult(() async {
      final rows = await _remote.fetchUsers(
        search: search,
        role: filter.role,
        isActive: filter.isActive,
      );
      // نحفظ القائمة الكاملة فقط، وليس نتائج بحث أو فلتر.
      final isFullList = (search == null || search.isEmpty) && filter.isEmpty;
      if (isFullList) {
        try {
          await _local.save(MembersLocalDataSource.usersKey, rows);
        } catch (_) {
          // الكاش تحسين فقط.
        }
      }
      return [for (final json in rows) parseMember(json)];
    });
  }

  @override
  Future<Result<Member>> setPosition({
    required int userId,
    int? positionId,
  }) {
    return guardResult(() async {
      return parseMember(await _remote.updateUserPosition(userId, positionId));
    });
  }

  @override
  Future<Result<Member>> setActive({
    required int userId,
    required bool isActive,
  }) {
    return guardResult(() async {
      return parseMember(await _remote.updateUserActive(userId, isActive));
    });
  }

  @override
  Future<Result<void>> deleteMember(int userId) {
    return guardResult(() async {
      await _remote.deleteUser(userId);
    });
  }
}
