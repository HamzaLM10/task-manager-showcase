import 'package:equatable/equatable.dart';

import '../../../../core/error/failures.dart';
import '../../../projects/domain/entities/project.dart';
import '../../domain/entities/task.dart';

sealed class TaskDetailsState extends Equatable {
  const TaskDetailsState();

  @override
  List<Object?> get props => const [];
}

/// لا نسخة من المهمة بعد (فتح مباشر بلا بيانات من القائمة).
final class TaskDetailsLoading extends TaskDetailsState {
  const TaskDetailsLoading();
}

final class TaskDetailsFailed extends TaskDetailsState {
  const TaskDetailsFailed(this.failure);

  final Failure failure;

  @override
  List<Object?> get props => [failure];
}

final class TaskDetailsLoaded extends TaskDetailsState {
  const TaskDetailsLoaded({
    required this.task,
    this.attachments,
    this.attachmentsFailure,
    this.isRefreshing = false,
    this.refreshFailure,
    this.failureTick = 0,
  });

  final Task task;

  /// كل مرفقات المهمة. null مع [attachmentsFailure] = null تعني "قيد
  /// التحميل".
  final List<ProjectAttachment>? attachments;
  final Failure? attachmentsFailure;
  final bool isRefreshing;

  /// فشل تحديث المهمة مع بقاء بياناتها القديمة. [failureTick] يزداد مع كل
  /// فشل حتى يصل للـ listener حتى لو تكرر نفس الخطأ.
  final Failure? refreshFailure;
  final int failureTick;

  bool get attachmentsLoading =>
      attachments == null && attachmentsFailure == null;

  TaskDetailsLoaded copyWith({
    Task? task,
    List<ProjectAttachment>? attachments,
    Failure? attachmentsFailure,
    bool clearAttachments = false,
    bool clearAttachmentsFailure = false,
    bool? isRefreshing,
    Failure? refreshFailure,
    int? failureTick,
  }) {
    return TaskDetailsLoaded(
      task: task ?? this.task,
      attachments: clearAttachments ? null : (attachments ?? this.attachments),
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
        task,
        attachments,
        attachmentsFailure,
        isRefreshing,
        refreshFailure,
        failureTick,
      ];
}
