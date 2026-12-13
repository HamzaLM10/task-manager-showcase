import '../../../../core/error/result.dart';
import '../entities/cached_list.dart';
import '../entities/invitation.dart';

abstract class InvitationsRepository {
  Future<CachedList<Invitation>?> getCachedInvitations();

  Future<Result<List<Invitation>>> getInvitations();

  Future<Result<void>> sendInvitation({
    required InvitationChannel channel,
    String? email,
    String? phone,
    required int positionId,
    required List<int> roleIds,
  });

  Future<Result<Invitation>> revokeInvitation(int id);
}
