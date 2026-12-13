import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/events/data_change_bus.dart';
import '../../../projects/domain/entities/project_enums.dart';
import '../../domain/entities/task_filter.dart';
import '../../domain/usecases/tasks_use_cases.dart';
import 'tasks_state.dart';

/// قائمة المهام المستقلة: تعرض الكاش فوراً إن وُجد ثم تحدّث من السيرفر،
/// وتُبقي البيانات القديمة ظاهرة لو فشل التحديث. البحث من السيرفر والفلتر
/// محلي.
class TasksCubit extends Cubit<TasksState> {
  TasksCubit({
    required GetCachedTasksUseCase getCached,
    required GetTasksUseCase getTasks,
    required DataChangeBus changes,
  })  : _getCached = getCached,
        _getTasks = getTasks,
        super(const TasksLoading()) {
    // أي إنشاء/تعديل/حذف مهمة من أي شاشة يحدّث القائمة بصمت.
    _changesSubscription = changes.stream.listen((change) {
      if (change == DataChange.tasks && state is! TasksLoading) {
        unawaited(fetch());
      }
    });
  }

  StreamSubscription<DataChange>? _changesSubscription;

  final GetCachedTasksUseCase _getCached;
  final GetTasksUseCase _getTasks;

  TaskFilter _filter = const TaskFilter();
  String _query = '';
  TasksOverview? _overview;

  // رقم الطلب يمنع استجابة قديمة من الكتابة فوق أحدث (الكتابة السريعة).
  int _requestId = 0;

  TaskFilter get filter => _filter;
  String get query => _query;

  /// تحميل أولي أو إعادة محاولة بعد فشل.
  Future<void> load() async {
    final cached = await _getCached();
    if (isClosed) {
      return;
    }
    if (cached == null) {
      emit(const TasksLoading());
    } else {
      final overview = TasksOverview.from(cached);
      _overview = overview;
      emit(
        TasksLoaded(
          items: _filter.apply(cached),
          overview: overview,
          isRefreshing: true,
        ),
      );
    }
    await fetch();
  }

  /// سحب للتحديث.
  Future<void> refresh() => fetch();

  Future<void> setQuery(String query) {
    final trimmed = query.trim();
    if (trimmed == _query) {
      return Future<void>.value();
    }
    _query = trimmed;
    return fetch();
  }

  Future<void> setFilter(TaskFilter filter) {
    if (filter == _filter) {
      return Future<void>.value();
    }
    _filter = filter;
    return fetch();
  }

  /// شريحة الحالة في أعلى الصفحة (null = الكل).
  Future<void> setStatus(ProjectStatus? status) {
    return setFilter(_filter.withStatus(status));
  }

  Future<void> fetch() async {
    final requestId = ++_requestId;

    final before = state;
    if (before is TasksLoaded) {
      emit(before.copyWith(isRefreshing: true));
    } else if (before is TasksFailed) {
      emit(const TasksLoading());
    }

    final result = await _getTasks(search: _query, filter: _filter);
    if (isClosed || requestId != _requestId) {
      return;
    }

    result.fold(
      (failure) {
        final current = state;
        if (current is TasksLoaded) {
          emit(
            current.copyWith(
              isRefreshing: false,
              refreshFailure: failure,
              failureTick: current.failureTick + 1,
            ),
          );
        } else {
          emit(TasksFailed(failure));
        }
      },
      (items) {
        final current = state;
        // الأرقام العلوية تُحسب من القائمة الكاملة فقط، فلا تتغير عند الفلترة.
        if (_query.isEmpty && _filter.isEmpty) {
          _overview = TasksOverview.from(items);
        }
        emit(
          TasksLoaded(
            items: items,
            overview: _overview ?? TasksOverview.from(items),
            failureTick: current is TasksLoaded ? current.failureTick : 0,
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
