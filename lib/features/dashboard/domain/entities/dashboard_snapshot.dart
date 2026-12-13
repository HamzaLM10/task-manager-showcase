import 'package:equatable/equatable.dart';

import 'dashboard_statistics.dart';
import 'upcoming_task.dart';

class DashboardSnapshot extends Equatable {
  const DashboardSnapshot({
    required this.statistics,
    required this.upcomingTasks,
    required this.unreadCount,
    required this.cachedAt,
  });

  final DashboardStatistics statistics;
  final List<UpcomingTask> upcomingTasks;
  final int unreadCount;
  final DateTime cachedAt;

  @override
  List<Object?> get props => [
        statistics,
        upcomingTasks,
        unreadCount,
        cachedAt,
      ];
}