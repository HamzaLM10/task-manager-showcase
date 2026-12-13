import '../../../../core/error/result.dart';
import '../../domain/entities/audit_log.dart';
import '../../domain/repositories/audit_logs_repository.dart';
import '../datasources/audit_logs_remote_data_source.dart';
import '../mappers/audit_logs_mappers.dart';

class AuditLogsRepositoryImpl implements AuditLogsRepository {
  const AuditLogsRepositoryImpl({required this.remote});

  final AuditLogsRemoteDataSource remote;

  @override
  Future<Result<AuditLogsPage>> getPage({
    required int page,
    required AuditLogFilter filter,
  }) {
    return guardResult(() async {
      final data = await remote.fetchPage(page: page, filter: filter);
      return AuditLogsPage(
        logs: [for (final json in data.items) parseAuditLog(json)],
        hasMore: data.hasNext,
      );
    });
  }
}
