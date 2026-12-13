import '../../../../core/error/result.dart';
import '../../../members/domain/entities/cached_list.dart';
import '../../domain/entities/work_report.dart';
import '../../domain/repositories/work_reports_repository.dart';
import '../datasources/work_reports_local_data_source.dart';
import '../datasources/work_reports_remote_data_source.dart';
import '../mappers/work_reports_mappers.dart';

class WorkReportsRepositoryImpl implements WorkReportsRepository {
  const WorkReportsRepositoryImpl({
    required WorkReportsRemoteDataSource remote,
    required WorkReportsLocalDataSource local,
  })  : _remote = remote,
        _local = local;

  final WorkReportsRemoteDataSource _remote;
  final WorkReportsLocalDataSource _local;

  /// المسودات خاصة بكاتبها، فلا تُعرض للمدير حتى لو وصلت.
  List<WorkReport> _visible(Iterable<Map<String, dynamic>> rows) {
    return [
      for (final report in rows.map(parseWorkReport))
        if (!report.isDraft) report,
    ]..sort(compareReportsNewestFirst);
  }

  @override
  Future<CachedList<WorkReport>?> getCachedReports() async {
    try {
      final cached = await _local.read();
      if (cached == null) {
        return null;
      }
      return CachedList(
        _visible(cached.rows.whereType<Map<String, dynamic>>()),
        cached.cachedAt,
      );
    } catch (_) {
      return null;
    }
  }

  @override
  Future<Result<List<WorkReport>>> getReports({String? search}) {
    return guardResult(() async {
      final rows = await _remote.fetchReports(search: search);
      if ((search ?? '').trim().isEmpty) {
        try {
          await _local.save(rows);
        } catch (_) {
          // الكاش تحسين فقط.
        }
      }
      return _visible(rows);
    });
  }

  @override
  Future<Result<WorkReport>> getReport(int id) {
    return guardResult(() async {
      return parseWorkReport(await _remote.fetchReport(id));
    });
  }
}
