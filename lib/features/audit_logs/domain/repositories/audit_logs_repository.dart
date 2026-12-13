import '../../../../core/error/result.dart';
import '../entities/audit_log.dart';

abstract interface class AuditLogsRepository {
  Future<Result<AuditLogsPage>> getPage({
    required int page,
    required AuditLogFilter filter,
  });
}
