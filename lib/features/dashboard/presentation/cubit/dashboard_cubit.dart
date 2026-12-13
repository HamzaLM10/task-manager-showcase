import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/events/data_change_bus.dart';
import '../../domain/entities/dashboard_statistics.dart';
import '../../domain/entities/upcoming_task.dart';
import '../../domain/usecases/dashboard_use_cases.dart';

part 'dashboard_state.dart';

class DashboardCubit extends Cubit<DashboardState> {
  DashboardCubit({
    required GetCachedDashboardUseCase getCached,
    required GetDashboardStatisticsUseCase getStatistics,
    required GetUpcomingTasksUseCase getUpcomingTasks,
    required GetUnreadNotificationsCountUseCase getUnreadCount,
    required DataChangeBus changes,
  })  : _getCached = getCached,
        _getStatistics = getStatistics,
        _getUpcomingTasks = getUpcomingTasks,
        _getUnreadCount = getUnreadCount,
        super(const DashboardLoading()) {
    // تغيّرت المشاريع أو المهام أو طلبات الموظفين (إنشاء/تعديل/حذف/قرار):
    // أرقام الإحصاء والمهام القادمة قديمة، نحدّثها بصمت.
    _changesSubscription = changes.stream.listen((change) {
      if ((change == DataChange.projects ||
              change == DataChange.tasks ||
              change == DataChange.ticketRequests) &&
          state is DashboardLoaded) {
        unawaited(refresh());
      }
    });
  }

  StreamSubscription<DataChange>? _changesSubscription;

  static const int _upcomingLimit = 3;

  final GetCachedDashboardUseCase _getCached;
  final GetDashboardStatisticsUseCase _getStatistics;
  final GetUpcomingTasksUseCase _getUpcomingTasks;
  final GetUnreadNotificationsCountUseCase _getUnreadCount;

  /// تحميل أولي أو إعادة محاولة بعد فشل. إن وُجد كاش نعرضه فوراً ثم نحدّث،
  /// وإلا يظهر الـ skeleton.
  Future<void> load() async {
    final cached = await _getCached(limit: _upcomingLimit);
    if (isClosed) {
      return;
    }
    if (cached == null) {
      emit(const DashboardLoading());
    } else {
      emit(
        DashboardLoaded(
          statistics: cached.statistics,
          upcomingTasks: cached.upcomingTasks,
          unreadCount: cached.unreadCount,
          cachedAt: cached.cachedAt,
          isRefreshing: true,
        ),
      );
    }
    await _fetch();
  }

  /// سحب للتحديث: يُبقي البيانات الحالية ظاهرة، ولو فشل لا يمسحها.
  Future<void> refresh() => _fetch();

  Future<void> _fetch() async {
    final current = state;
    final previous = current is DashboardLoaded ? current : null;

    // الطلبات الثلاثة بالتوازي. الإحصائيات هي الأساس، والبقية بأفضل جهد.
    final (stats, tasks, unread) = await (
      _getStatistics(),
      _getUpcomingTasks(limit: _upcomingLimit),
      _getUnreadCount(),
    ).wait;

    if (isClosed) {
      return;
    }

    stats.fold(
      (failure) {
        if (previous == null) {
          emit(DashboardFailed(failure));
        } else {
          emit(
            previous.copyWith(
              isRefreshing: false,
              refreshFailure: failure,
              failureTick: previous.failureTick + 1,
            ),
          );
        }
      },
      (statistics) {
        emit(
          DashboardLoaded(
            statistics: statistics,
            upcomingTasks: tasks.fold<List<UpcomingTask>>(
              (_) => previous?.upcomingTasks ?? const [],
              (data) => data,
            ),
            unreadCount: unread.fold<int>(
              (_) => previous?.unreadCount ?? 0,
              (data) => data,
            ),
            failureTick: previous?.failureTick ?? 0,
          ),
        );
      },
    );
  }

  @override
  Future<void> close() async {
    await _changesSubscription?.cancel();
    return super.close();
  }
}
