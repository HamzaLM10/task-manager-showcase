import '../../../../core/error/result.dart';
import '../../domain/entities/cached_list.dart';
import '../../domain/entities/invitation.dart';
import '../../domain/repositories/invitations_repository.dart';
import '../datasources/members_local_data_source.dart';
import '../datasources/members_remote_data_source.dart';
import '../mappers/members_mappers.dart';

class InvitationsRepositoryImpl implements InvitationsRepository {
  const InvitationsRepositoryImpl({
    required MembersRemoteDataSource remote,
    required MembersLocalDataSource local,
  })  : _remote = remote,
        _local = local;

  final MembersRemoteDataSource _remote;
  final MembersLocalDataSource _local;

  @override
  Future<CachedList<Invitation>?> getCachedInvitations() async {
    try {
      final cached = await _local.read(MembersLocalDataSource.invitationsKey);
      if (cached == null) {
        return null;
      }
      return CachedList(
        sortInvitations([for (final json in cached.rows) parseInvitation(json)]),
        cached.cachedAt,
      );
    } catch (_) {
      return null;
    }
  }

  @override
  Future<Result<List<Invitation>>> getInvitations() {
    return guardResult(() async {
      final rows = await _remote.fetchInvitations();
      try {
        await _local.save(MembersLocalDataSource.invitationsKey, rows);
      } catch (_) {
        // الكاش تحسين فقط.
      }
      return sortInvitations([for (final json in rows) parseInvitation(json)]);
    });
  }

  @override
  Future<Result<void>> sendInvitation({
    required InvitationChannel channel,
    String? email,
    String? phone,
    required int positionId,
    required List<int> roleIds,
  }) {
    return guardResult(() async {
      await _remote.sendInvitation(
        channel: channel.apiValue,
        email: email,
        phone: phone,
        positionId: positionId,
        roleIds: roleIds,
      );
    });
  }

  @override
  Future<Result<Invitation>> revokeInvitation(int id) {
    return guardResult(() async {
      return parseInvitation(await _remote.revokeInvitation(id));
    });
  }
}
