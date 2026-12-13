import 'package:equatable/equatable.dart';

import '../../../../core/error/failures.dart';
import '../../domain/entities/project.dart';
import '../../domain/entities/project_filter.dart';

sealed class ProjectsState extends Equatable {
  const ProjectsState();

  @override
  List<Object?> get props => const [];
}

final class ProjectsLoading extends ProjectsState {
  const ProjectsLoading();
}

final class ProjectsFailed extends ProjectsState {
  const ProjectsFailed(this.failure);

  final Failure failure;

  @override
  List<Object?> get props => [failure];
}

final class ProjectsLoaded extends ProjectsState {
  const ProjectsLoaded({
    required this.items,
    required this.overview,
    this.isRefreshing = false,
    this.refreshFailure,
    this.failureTick = 0,
  });

  /// المشاريع الظاهرة (بعد البحث والفلتر).
  final List<Project> items;

  /// أرقام بطاقات الملخص من آخر قائمة كاملة (لا تتأثر بالفلتر).
  final ProjectsOverview overview;
  final bool isRefreshing;

  /// فشل تحديث لاحق مع بقاء البيانات القديمة. [failureTick] يزداد مع كل
  /// فشل حتى يصل للـ listener حتى لو تكرر نفس الخطأ.
  final Failure? refreshFailure;
  final int failureTick;

  ProjectsLoaded copyWith({
    List<Project>? items,
    ProjectsOverview? overview,
    bool? isRefreshing,
    Failure? refreshFailure,
    int? failureTick,
  }) {
    return ProjectsLoaded(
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
