import 'dart:async';

import '../../../../core/error/result.dart';
import '../../../members/domain/entities/cached_list.dart';
import '../../../members/presentation/cubit/items_cubit.dart';
import '../../domain/entities/work_report.dart';
import '../../domain/usecases/work_reports_use_cases.dart';

/// قائمة تقارير الموظفين. يعيد استعمال أساس القوائم المشترك (كاش أولاً ثم
/// تحديث، وبقاء البيانات القديمة عند فشل التحديث). البحث يُرسل للسيرفر،
/// وفلتر الفترة محلياً في الصفحة.
class WorkReportsCubit extends ItemsCubit<WorkReport> {
  WorkReportsCubit({
    required GetCachedWorkReportsUseCase getCached,
    required GetWorkReportsUseCase getReports,
  })  : _getCached = getCached,
        _getReports = getReports;

  final GetCachedWorkReportsUseCase _getCached;
  final GetWorkReportsUseCase _getReports;

  String _query = '';

  String get query => _query;

  @override
  Future<CachedList<WorkReport>?> readCache() => _getCached();

  @override
  Future<Result<List<WorkReport>>> fetchRemote() {
    return _getReports(search: _query);
  }

  /// بحث من السيرفر (الصفحة تؤخّره بـ debounce).
  Future<void> setQuery(String value) {
    final next = value.trim();
    if (next == _query) {
      return Future.value();
    }
    _query = next;
    return fetch();
  }
}
