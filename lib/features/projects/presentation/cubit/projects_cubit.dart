import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/events/data_change_bus.dart';

import '../../domain/entities/project_enums.dart';
import '../../domain/entities/project_filter.dart';
import '../../domain/usecases/projects_use_cases.dart';
import 'projects_state.dart';

/// قائمة المشاريع: تعرض الكاش فوراً إن وُجد ثم تحدّث من السيرفر، وتُبقي
/// البيانات القديمة ظاهرة لو فشل التحديث. البحث والفلتر من السيرفر.
class ProjectsCubit extends Cubit<ProjectsState> {
  ProjectsCubit({
    required GetCachedProjectsUseCase getCached,
    required GetProjectsUseCase getProjects,
    required DataChangeBus changes,
  })  : _getCached = getCached,
        _getProjects = getProjects,
        super(const ProjectsLoading()) {
    // أي إنشاء/تعديل/حذف مشروع من أي شاشة يحدّث القائمة بصمت.
    _changesSubscription = changes.stream.listen((change) {
      if (change == DataChange.projects && state is! ProjectsLoading) {
        unawaited(fetch());
      }
    });
  }

  StreamSubscription<DataChange>? _changesSubscription;

  final GetCachedProjectsUseCase _getCached;
  final GetProjectsUseCase _getProjects;

  ProjectFilter _filter = const ProjectFilter();
  String _query = '';
  ProjectsOverview? _overview;

  // رقم الطلب يمنع استجابة قديمة من الكتابة فوق أحدث (الكتابة السريعة).
  int _requestId = 0;

  ProjectFilter get filter => _filter;
  String get query => _query;

  /// تحميل أولي أو إعادة محاولة بعد فشل.
  Future<void> load() async {
    final cached = await _getCached();
    if (isClosed) {
      return;
    }
    if (cached == null) {
      emit(const ProjectsLoading());
    } else {
      final overview = ProjectsOverview.from(cached);
      _overview = overview;
      emit(
        ProjectsLoaded(
          items: cached,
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

  Future<void> setFilter(ProjectFilter filter) {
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
    if (before is ProjectsLoaded) {
      emit(before.copyWith(isRefreshing: true));
    } else if (before is ProjectsFailed) {
      emit(const ProjectsLoading());
    }

    final result = await _getProjects(search: _query, filter: _filter);
    if (isClosed || requestId != _requestId) {
      return;
    }

    result.fold(
      (failure) {
        final current = state;
        if (current is ProjectsLoaded) {
          emit(
            current.copyWith(
              isRefreshing: false,
              refreshFailure: failure,
              failureTick: current.failureTick + 1,
            ),
          );
        } else {
          emit(ProjectsFailed(failure));
        }
      },
      (items) {
        final current = state;
        // الأرقام العلوية تُحسب من القائمة الكاملة فقط، فلا تتغير عند الفلترة.
        if (_query.isEmpty && _filter.isEmpty) {
          _overview = ProjectsOverview.from(items);
        }
        emit(
          ProjectsLoaded(
            items: items,
            overview: _overview ?? ProjectsOverview.from(items),
            failureTick: current is ProjectsLoaded ? current.failureTick : 0,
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
