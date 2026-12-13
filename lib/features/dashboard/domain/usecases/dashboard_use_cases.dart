import '../../../../core/error/result.dart';
import '../entities/dashboard_snapshot.dart';
import '../entities/dashboard_statistics.dart';
import '../entities/upcoming_task.dart';
import '../repositories/dashboard_repository.dart';

class GetCachedDashboardUseCase {
  const GetCachedDashboardUseCase(this._repository);

  final DashboardRepository _repository;

  Future<DashboardSnapshot?> call({int limit = 3}) {
    return _repository.getCachedSnapshot(limit: limit);
  }
}

class GetDashboardStatisticsUseCase {
  const GetDashboardStatisticsUseCase(this._repository);

  final DashboardRepository _repository;

  Future<Result<DashboardStatistics>> call() => _repository.getStatistics();
}

class GetUpcomingTasksUseCase {
  const GetUpcomingTasksUseCase(this._repository);

  final DashboardRepository _repository;

  Future<Result<List<UpcomingTask>>> call({int limit = 3}) {
    return _repository.getUpcomingTasks(limit: limit);
  }
}

class GetUnreadNotificationsCountUseCase {
  const GetUnreadNotificationsCountUseCase(this._repository);

  final DashboardRepository _repository;

  Future<Result<int>> call() => _repository.getUnreadNotificationsCount();
}