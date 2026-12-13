import '../../../../core/error/result.dart';
import '../entities/dashboard_snapshot.dart';
import '../entities/dashboard_statistics.dart';
import '../entities/upcoming_task.dart';

abstract class DashboardRepository {
  /// آخر لقطة محفوظة محلياً، أو null إن لم توجد أو تعذرت قراءتها.
  Future<DashboardSnapshot?> getCachedSnapshot({int limit = 3});

  Future<Result<DashboardStatistics>> getStatistics();

  /// أقرب المهام غير المكتملة حسب تاريخ الانتهاء.
  Future<Result<List<UpcomingTask>>> getUpcomingTasks({int limit = 3});

  Future<Result<int>> getUnreadNotificationsCount();
}