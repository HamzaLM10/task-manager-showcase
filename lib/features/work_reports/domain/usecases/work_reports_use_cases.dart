import '../../../../core/error/result.dart';
import '../../../members/domain/entities/cached_list.dart';
import '../entities/work_report.dart';
import '../repositories/work_reports_repository.dart';

class GetCachedWorkReportsUseCase {
  const GetCachedWorkReportsUseCase(this._repository);

  final WorkReportsRepository _repository;

  Future<CachedList<WorkReport>?> call() => _repository.getCachedReports();
}

class GetWorkReportsUseCase {
  const GetWorkReportsUseCase(this._repository);

  final WorkReportsRepository _repository;

  Future<Result<List<WorkReport>>> call({String? search}) {
    return _repository.getReports(search: search);
  }
}

class GetWorkReportUseCase {
  const GetWorkReportUseCase(this._repository);

  final WorkReportsRepository _repository;

  Future<Result<WorkReport>> call(int id) => _repository.getReport(id);
}
