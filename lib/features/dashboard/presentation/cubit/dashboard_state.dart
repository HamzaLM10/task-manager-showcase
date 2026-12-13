part of 'dashboard_cubit.dart';

sealed class DashboardState extends Equatable {
  const DashboardState();

  @override
  List<Object?> get props => const [];
}

final class DashboardLoading extends DashboardState {
  const DashboardLoading();
}

final class DashboardFailed extends DashboardState {
  const DashboardFailed(this.failure);

  final Failure failure;

  @override
  List<Object?> get props => [failure];
}

final class DashboardLoaded extends DashboardState {
  const DashboardLoaded({
    required this.statistics,
    required this.upcomingTasks,
    required this.unreadCount,
    this.cachedAt,
    this.isRefreshing = false,
    this.refreshFailure,
    this.failureTick = 0,
  });

  final DashboardStatistics statistics;
  final List<UpcomingTask> upcomingTasks;
  final int unreadCount;

  /// غير null يعني أن البيانات من الكاش المحلي ولم تُحدَّث من السيرفر بعد.
  final DateTime? cachedAt;

  /// تحديث من السيرفر جارٍ والبيانات المعروضة قديمة.
  final bool isRefreshing;

  /// فشل تحديث لاحق مع بقاء البيانات القديمة. [failureTick] يزداد مع كل
  /// فشل حتى يصل للـ listener حتى لو تكرر نفس الخطأ.
  final Failure? refreshFailure;
  final int failureTick;

  bool get isFromCache => cachedAt != null;

  DashboardLoaded copyWith({
    bool? isRefreshing,
    Failure? refreshFailure,
    int? failureTick,
  }) {
    return DashboardLoaded(
      statistics: statistics,
      upcomingTasks: upcomingTasks,
      unreadCount: unreadCount,
      cachedAt: cachedAt,
      isRefreshing: isRefreshing ?? this.isRefreshing,
      refreshFailure: refreshFailure ?? this.refreshFailure,
      failureTick: failureTick ?? this.failureTick,
    );
  }

  @override
  List<Object?> get props => [
        statistics,
        upcomingTasks,
        unreadCount,
        cachedAt,
        isRefreshing,
        refreshFailure,
        failureTick,
      ];
}