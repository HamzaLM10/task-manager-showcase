import '../../../../core/error/result.dart';
import '../entities/cached_list.dart';
import '../entities/member.dart';
import '../entities/member_filter.dart';

abstract class MembersRepository {
  /// آخر قائمة (بلا فلتر) محفوظة محلياً، أو null.
  Future<CachedList<Member>?> getCachedMembers();

  Future<Result<List<Member>>> getMembers({
    String? search,
    MemberFilter filter = const MemberFilter(),
  });

  Future<Result<Member>> setPosition({
    required int userId,
    int? positionId,
  });

  Future<Result<Member>> setActive({
    required int userId,
    required bool isActive,
  });

  Future<Result<void>> deleteMember(int userId);
}
