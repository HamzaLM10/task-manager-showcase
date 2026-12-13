import '../../../../core/error/result.dart';
import '../../../members/domain/entities/cached_list.dart';
import '../entities/work_report.dart';

abstract class WorkReportsRepository {
  /// القائمة الكاملة غير المبحوثة من الكاش (null إن لم توجد).
  Future<CachedList<WorkReport>?> getCachedReports();

  /// [search] يُرسل للسيرفر. القائمة غير المبحوثة وحدها تُخزَّن في الكاش.
  Future<Result<List<WorkReport>>> getReports({String? search});

  Future<Result<WorkReport>> getReport(int id);
}
