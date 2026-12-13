import '../../../../core/error/result.dart';
import '../../domain/entities/cached_list.dart';
import '../../domain/entities/position.dart';
import '../../domain/repositories/positions_repository.dart';
import '../datasources/members_local_data_source.dart';
import '../datasources/members_remote_data_source.dart';
import '../mappers/members_mappers.dart';

class PositionsRepositoryImpl implements PositionsRepository {
  const PositionsRepositoryImpl({
    required MembersRemoteDataSource remote,
    required MembersLocalDataSource local,
  })  : _remote = remote,
        _local = local;

  final MembersRemoteDataSource _remote;
  final MembersLocalDataSource _local;

  @override
  Future<CachedList<Position>?> getCachedPositions() async {
    try {
      final cached = await _local.read(MembersLocalDataSource.positionsKey);
      if (cached == null) {
        return null;
      }
      return CachedList(
        [for (final json in cached.rows) parsePosition(json)],
        cached.cachedAt,
      );
    } catch (_) {
      return null;
    }
  }

  @override
  Future<Result<List<Position>>> getPositions() {
    return guardResult(() async {
      final rows = await _remote.fetchPositions();
      try {
        await _local.save(MembersLocalDataSource.positionsKey, rows);
      } catch (_) {
        // الكاش تحسين فقط.
      }
      return [for (final json in rows) parsePosition(json)];
    });
  }

  @override
  Future<Result<Position>> createPosition({
    required String name,
    bool isActive = true,
  }) {
    return guardResult(() async {
      return parsePosition(await _remote.createPosition(name, isActive));
    });
  }

  @override
  Future<Result<Position>> updatePosition({
    required int id,
    String? name,
    bool? isActive,
  }) {
    return guardResult(() async {
      final json = await _remote.updatePosition(
        id,
        name: name,
        isActive: isActive,
      );
      return parsePosition(json);
    });
  }
}
