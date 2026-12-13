import 'package:equatable/equatable.dart';

import '../../../../core/error/failures.dart';
import '../../domain/entities/project.dart';
import '../../domain/entities/project_task.dart';

sealed class ProjectDetailsState extends Equatable {
  const ProjectDetailsState();

  @override
  List<Object?> get props => const [];
}

/// لا نسخة من المشروع بعد (فتح مباشر بلا بيانات من القائمة).
final class ProjectDetailsLoading extends ProjectDetailsState {
  const ProjectDetailsLoading();
}

final class ProjectDetailsFailed extends ProjectDetailsState {
  const ProjectDetailsFailed(this.failure);

  final Failure failure;

  @override
  List<Object?> get props => [failure];
}

final class ProjectDetailsLoaded extends ProjectDetailsState {
  const ProjectDetailsLoaded({
    required this.project,
    this.tasks,
    this.tasksFailure,
    this.attachments,
    this.attachmentsFailure,
    this.isRefreshing = false,
    this.refreshFailure,
    this.failureTick = 0,
  });

  final Project project;

  /// مهام المشروع. null مع [tasksFailure] = null تعني "قيد التحميل".
  final List<ProjectTask>? tasks;

  /// فشل جلب المهام وحدها، فيظهر داخل قسم المهام ولا يُسقط الصفحة.
  final Failure? tasksFailure;

  /// كل مرفقات المشروع (مرفقاته ومرفقات مهامه). null مع
  /// [attachmentsFailure] = null تعني "قيد التحميل".
  final List<ProjectAttachment>? attachments;
  final Failure? attachmentsFailure;
  final bool isRefreshing;

  /// فشل تحديث المشروع مع بقاء بياناته القديمة. [failureTick] يزداد مع كل
  /// فشل حتى يصل للـ listener حتى لو تكرر نفس الخطأ.
  final Failure? refreshFailure;
  final int failureTick;

  bool get tasksLoading => tasks == null && tasksFailure == null;

  bool get attachmentsLoading =>
      attachments == null && attachmentsFailure == null;

  ProjectDetailsLoaded copyWith({
    Project? project,
    List<ProjectTask>? tasks,
    Failure? tasksFailure,
    bool clearTasks = false,
    bool clearTasksFailure = false,
    List<ProjectAttachment>? attachments,
    Failure? attachmentsFailure,
    bool clearAttachments = false,
    bool clearAttachmentsFailure = false,
    bool? isRefreshing,
    Failure? refreshFailure,
    int? failureTick,
  }) {
    return ProjectDetailsLoaded(
      project: project ?? this.project,
      tasks: clearTasks ? null : (tasks ?? this.tasks),
      tasksFailure:
          clearTasksFailure ? null : (tasksFailure ?? this.tasksFailure),
      attachments:
          clearAttachments ? null : (attachments ?? this.attachments),
      attachmentsFailure: clearAttachmentsFailure
          ? null
          : (attachmentsFailure ?? this.attachmentsFailure),
      isRefreshing: isRefreshing ?? this.isRefreshing,
      refreshFailure: refreshFailure ?? this.refreshFailure,
      failureTick: failureTick ?? this.failureTick,
    );
  }

  @override
  List<Object?> get props => [
        project,
        tasks,
        tasksFailure,
        attachments,
        attachmentsFailure,
        isRefreshing,
        refreshFailure,
        failureTick,
      ];
}
