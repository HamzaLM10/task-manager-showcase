import '../../../../core/error/result.dart';
import '../entities/audit_log.dart';
import '../repositories/audit_logs_repository.dart';

class GetAuditLogsUseCase {
  const GetAuditLogsUseCase(this._repository);

  final AuditLogsRepository _repository;

  Future<Result<AuditLogsPage>> call({
    required int page,
    required AuditLogFilter filter,
  }) {
    return _repository.getPage(page: page, filter: filter);
  }
}
