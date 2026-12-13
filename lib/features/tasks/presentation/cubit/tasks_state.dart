import 'package:equatable/equatable.dart';

import '../../../../core/error/failures.dart';
import '../../domain/entities/task.dart';
import '../../domain/entities/task_filter.dart';

sealed class TasksState extends Equatable {
  const TasksState();

  @override
  List<Object?> get props => const [];
}

final class TasksLoading extends TasksState {
  const TasksLoading();
}

final class TasksFailed extends TasksState {
  const TasksFailed(this.failure);

  final Failure failure;

  @override
  List<Object?> get props => [failure];
}

final class TasksLoaded extends TasksState {
  const TasksLoaded({
    required this.items,
    required this.overview,
    this.isRefreshing = false,
    this.refreshFailure,
    this.failureTick = 0,
  });

  /// المهام الظاهرة (بعد البحث والفلتر).
  final List<Task> items;

  /// أرقام بطاقات الملخص من آخر قائمة كاملة (لا تتأثر بالفلتر).
  final TasksOverview overview;
  final bool isRefreshing;

  /// فشل تحديث لاحق مع بقاء البيانات القديمة. [failureTick] يزداد مع كل
  /// فشل حتى يصل للـ listener حتى لو تكرر نفس الخطأ.
  final Failure? refreshFailure;
  final int failureTick;

  TasksLoaded copyWith({
    List<Task>? items,
    TasksOverview? overview,
    bool? isRefreshing,
    Failure? refreshFailure,
    int? failureTick,
  }) {
    return TasksLoaded(
      items: items ?? this.items,
      overview: overview ?? this.overview,
      isRefreshing: isRefreshing ?? this.isRefreshing,
      refreshFailure: refreshFailure ?? this.refreshFailure,
      failureTick: failureTick ?? this.failureTick,
    );
  }

  @override
  List<Object?> get props => [
        items,
        overview,
        isRefreshing,
        refreshFailure,
        failureTick,
      ];
}
