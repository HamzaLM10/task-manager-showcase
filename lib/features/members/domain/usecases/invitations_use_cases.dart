import '../../../../core/error/result.dart';
import '../entities/cached_list.dart';
import '../entities/invitation.dart';
import '../repositories/invitations_repository.dart';

class GetCachedInvitationsUseCase {
  const GetCachedInvitationsUseCase(this._repository);

  final InvitationsRepository _repository;

  Future<CachedList<Invitation>?> call() => _repository.getCachedInvitations();
}

class GetInvitationsUseCase {
  const GetInvitationsUseCase(this._repository);

  final InvitationsRepository _repository;

  Future<Result<List<Invitation>>> call() => _repository.getInvitations();
}

class SendInvitationUseCase {
  const SendInvitationUseCase(this._repository);

  final InvitationsRepository _repository;

  Future<Result<void>> call({
    required InvitationChannel channel,
    String? email,
    String? phone,
    required int positionId,
    required List<int> roleIds,
  }) {
    return _repository.sendInvitation(
      channel: channel,
      email: email,
      phone: phone,
      positionId: positionId,
      roleIds: roleIds,
    );
  }
}

class RevokeInvitationUseCase {
  const RevokeInvitationUseCase(this._repository);

  final InvitationsRepository _repository;

  Future<Result<Invitation>> call(int id) => _repository.revokeInvitation(id);
}
