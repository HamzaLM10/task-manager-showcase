import 'dart:async';

import '../../../../core/error/failures.dart';
import '../../../../core/error/result.dart';
import '../../domain/entities/cached_list.dart';
import '../../domain/entities/invitation.dart';
import '../../domain/usecases/invitations_use_cases.dart';
import 'items_cubit.dart';

class InvitationsCubit extends ItemsCubit<Invitation> {
  InvitationsCubit({
    required GetCachedInvitationsUseCase getCached,
    required GetInvitationsUseCase getInvitations,
    required SendInvitationUseCase sendInvitation,
    required RevokeInvitationUseCase revokeInvitation,
  })  : _getCached = getCached,
        _getInvitations = getInvitations,
        _sendInvitation = sendInvitation,
        _revokeInvitation = revokeInvitation;

  final GetCachedInvitationsUseCase _getCached;
  final GetInvitationsUseCase _getInvitations;
  final SendInvitationUseCase _sendInvitation;
  final RevokeInvitationUseCase _revokeInvitation;

  @override
  Future<CachedList<Invitation>?> readCache() => _getCached();

  @override
  Future<Result<List<Invitation>>> fetchRemote() => _getInvitations();

  /// السيرفر لا يعيد كائن الدعوة بعد الإرسال، لذلك نعيد تحميل القائمة.
  Future<Failure?> send({
    required InvitationChannel channel,
    String? email,
    String? phone,
    required int positionId,
    required List<int> roleIds,
  }) async {
    final result = await _sendInvitation(
      channel: channel,
      email: email,
      phone: phone,
      positionId: positionId,
      roleIds: roleIds,
    );
    return result.fold<Failure?>(
      (failure) => failure,
      (_) {
        unawaited(refresh());
        return null;
      },
    );
  }

  Future<Failure?> revoke(Invitation invitation) async {
    final result = await _revokeInvitation(invitation.id);
    return result.fold<Failure?>(
      (failure) => failure,
      (updated) {
        updateItems(
          (items) => [
            for (final item in items) item.id == updated.id ? updated : item,
          ],
        );
        return null;
      },
    );
  }
}
