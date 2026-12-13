import '../../../../core/error/result.dart';
import '../entities/cached_list.dart';
import '../entities/member.dart';
import '../entities/member_filter.dart';
import '../repositories/members_repository.dart';

class GetCachedMembersUseCase {
  const GetCachedMembersUseCase(this._repository);

  final MembersRepository _repository;

  Future<CachedList<Member>?> call() => _repository.getCachedMembers();
}

class GetMembersUseCase {
  const GetMembersUseCase(this._repository);

  final MembersRepository _repository;

  Future<Result<List<Member>>> call({
    String? search,
    MemberFilter filter = const MemberFilter(),
  }) {
    return _repository.getMembers(search: search, filter: filter);
  }
}

class SetMemberPositionUseCase {
  const SetMemberPositionUseCase(this._repository);

  final MembersRepository _repository;

  Future<Result<Member>> call({required int userId, int? positionId}) {
    return _repository.setPosition(userId: userId, positionId: positionId);
  }
}

class SetMemberActiveUseCase {
  const SetMemberActiveUseCase(this._repository);

  final MembersRepository _repository;

  Future<Result<Member>> call({required int userId, required bool isActive}) {
    return _repository.setActive(userId: userId, isActive: isActive);
  }
}

class DeleteMemberUseCase {
  const DeleteMemberUseCase(this._repository);

  final MembersRepository _repository;

  Future<Result<void>> call(int userId) => _repository.deleteMember(userId);
}
