import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/error/result.dart';
import '../../../../core/events/data_change_bus.dart';
import '../../../projects/domain/entities/project.dart';
import '../../domain/entities/task.dart';
import '../../domain/usecases/tasks_use_cases.dart';
import 'task_details_state.dart';

/// تفاصيل مهمة. إن وصلتنا نسخة من القائمة نعرضها فوراً ثم نحدّثها من
/// السيرفر، ونجلب المرفقات بالتوازي. فشل المرفقات منفصل عن فشل المهمة،
/// فيظهر داخل تبويبه ولا يُسقط الصفحة.
class TaskDetailsCubit extends Cubit<TaskDetailsState> {
  TaskDetailsCubit({
    required this.taskId,
    required Task? initial,
    required GetTaskUseCase getTask,
    required GetTaskAttachmentsUseCase getAttachments,
    required DeleteTaskUseCase deleteTask,
    required DataChangeBus changes,
  })  : _getTask = getTask,
        _getAttachments = getAttachments,
        _deleteTask = deleteTask,
        super(
          initial == null
              ? const TaskDetailsLoading()
              : TaskDetailsLoaded(task: initial, isRefreshing: true),
        ) {
    // تعديل أو تغيير على المهام (مثلاً من نموذج التعديل): نحدّث بصمت. أثناء
    // الحذف نتجاهل الأحداث حتى لا نطلب مهمة محذوفة.
    _changesSubscription = changes.stream.listen((change) {
      if (change == DataChange.tasks &&
          !_deleting &&
          state is TaskDetailsLoaded) {
        unawaited(load());
      }
    });
  }

  final int taskId;
  final GetTaskUseCase _getTask;
  final GetTaskAttachmentsUseCase _getAttachments;
  final DeleteTaskUseCase _deleteTask;

  StreamSubscription<DataChange>? _changesSubscription;
  bool _deleting = false;

  /// تحميل أولي، أو إعادة محاولة بعد فشل، أو سحب للتحديث.
  Future<void> load() async {
    final before = state;
    if (before is TaskDetailsFailed) {
      emit(const TaskDetailsLoading());
    } else if (before is TaskDetailsLoaded) {
      // نُبقي المرفقات القديمة ظاهرة أثناء التحديث.
      emit(
        before.copyWith(isRefreshing: true, clearAttachmentsFailure: true),
      );
    }

    // الطلبان يبدآن معاً.
    final taskFuture = _getTask(taskId);
    final attachmentsFuture = _getAttachments(taskId);

    final taskResult = await taskFuture;
    if (isClosed) {
      return;
    }
    taskResult.fold(
      (failure) {
        final current = state;
        if (current is TaskDetailsLoaded) {
          emit(
            current.copyWith(
              isRefreshing: false,
              refreshFailure: failure,
              failureTick: current.failureTick + 1,
            ),
          );
        } else {
          emit(TaskDetailsFailed(failure));
        }
      },
      (task) {
        final current = state;
        emit(
          current is TaskDetailsLoaded
              ? current.copyWith(task: task, isRefreshing: false)
              : TaskDetailsLoaded(task: task),
        );
      },
    );

    await _applyAttachments(attachmentsFuture);
  }

  /// يحذف المهمة. null = نجح، وإلا سبب الفشل.
  Future<Failure?> delete() async {
    _deleting = true;
    final result = await _deleteTask(taskId);
    return result.fold<Failure?>(
      (failure) {
        _deleting = false;
        return failure;
      },
      (_) => null,
    );
  }

  /// إعادة جلب المرفقات وحدها بعد فشلها.
  Future<void> retryAttachments() async {
    final current = state;
    if (current is! TaskDetailsLoaded) {
      return;
    }
    emit(
      current.copyWith(clearAttachments: true, clearAttachmentsFailure: true),
    );
    await _applyAttachments(_getAttachments(taskId));
  }

  Future<void> _applyAttachments(
    Future<Result<List<ProjectAttachment>>> future,
  ) async {
    final result = await future;
    if (isClosed) {
      return;
    }
    final current = state;
    if (current is! TaskDetailsLoaded) {
      return;
    }
    result.fold(
      (failure) => emit(current.copyWith(attachmentsFailure: failure)),
      (attachments) => emit(
        current.copyWith(
          attachments: attachments,
          clearAttachmentsFailure: true,
        ),
      ),
    );
  }

  @override
  Future<void> close() async {
    await _changesSubscription?.cancel();
    return super.close();
  }
}
