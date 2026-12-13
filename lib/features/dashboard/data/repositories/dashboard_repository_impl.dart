import '../../../../core/error/result.dart';
import '../../domain/entities/dashboard_snapshot.dart';
import '../../domain/entities/dashboard_statistics.dart';
import '../../domain/entities/upcoming_task.dart';
import '../../domain/repositories/dashboard_repository.dart';
import '../datasources/dashboard_local_data_source.dart';
import '../datasources/dashboard_remote_data_source.dart';
import '../mappers/dashboard_mappers.dart';
import '../models/dashboard_statistics_model.dart';
import '../models/upcoming_task_model.dart';

class DashboardRepositoryImpl implements DashboardRepository {
  const DashboardRepositoryImpl({
    required DashboardRemoteDataSource remote,
    required DashboardLocalDataSource local,
  })  : _remote = remote,
        _local = local;

  final DashboardRemoteDataSource _remote;
  final DashboardLocalDataSource _local;

  @override
  Future<DashboardSnapshot?> getCachedSnapshot({int limit = 3}) async {
    try {
      final cachedStatistics = await _local.readStatistics();
      if (cachedStatistics == null) {
        return null;
      }
      final cachedTasks = await _local.readUpcomingTasks();
      final unread = await _local.readUnreadCount();
      return DashboardSnapshot(
        statistics:
            DashboardStatisticsModel.fromJson(cachedStatistics.value).toEntity(),
        upcomingTasks: cachedTasks
            .map((json) => UpcomingTaskModel.fromJson(json).toEntity())
            .take(limit)
            .toList(),
        unreadCount: unread ?? 0,
        cachedAt: cachedStatistics.cachedAt,
      );
    } catch (_) {
      // كاش تالف أو قاعدة غير متاحة: نتعامل معه كأنه غير موجود.
      return null;
    }
  }

  @override
  Future<Result<DashboardStatistics>> getStatistics() {
    return guardResult(() async {
      final json = await _remote.fetchStatisticsJson();
      if (json.isNotEmpty) {
        await _saveQuietly(() => _local.saveStatistics(json));
      }
      return DashboardStatisticsModel.fromJson(json).toEntity();
    });
  }

  @override
  Future<Result<List<UpcomingTask>>> getUpcomingTasks({int limit = 3}) {
    return guardResult(() async {
      final rawTasks = await _remote.fetchTasksJson();
      final open = [
        for (final json in rawTasks)
          (json: json, task: UpcomingTaskModel.fromJson(json).toEntity()),
      ].where((entry) => entry.task.status != TaskStatus.completed).toList()
        ..sort((a, b) => _byEndDate(a.task, b.task));
      final top = open.take(limit).toList();
      await _saveQuietly(
        () => _local.saveUpcomingTasks([for (final entry in top) entry.json]),
      );
      return [for (final entry in top) entry.task];
    });
  }

  @override
  Future<Result<int>> getUnreadNotificationsCount() {
    return guardResult(() async {
      final count = await _remote.fetchUnreadNotificationsCount();
      await _saveQuietly(() => _local.saveUnreadCount(count));
      return count;
    });
  }

  /// فشل الكتابة في الكاش لا يجب أن يفشّل طلباً نجح من السيرفر.
  Future<void> _saveQuietly(Future<void> Function() action) async {
    try {
      await action();
    } catch (_) {
      // الكاش تحسين فقط، فنتجاهل الخطأ.
    }
  }

  /// الأقرب موعداً أولاً، والمهام بلا تاريخ في النهاية.
  static int _byEndDate(UpcomingTask a, UpcomingTask b) {
    final first = a.endDate;
    final second = b.endDate;
    if (first == null && second == null) {
      return 0;
    }
    if (first == null) {
      return 1;
    }
    if (second == null) {
      return -1;
    }
    return first.compareTo(second);
  }
}