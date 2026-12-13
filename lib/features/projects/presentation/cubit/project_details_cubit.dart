import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/error/result.dart';
import '../../../../core/events/data_change_bus.dart';
import '../../domain/entities/project.dart';
import '../../domain/entities/project_task.dart';
import '../../domain/usecases/projects_use_cases.dart';
import 'project_details_state.dart';

/// تفاصيل مشروع. إن وصلتنا نسخة من القائمة نعرضها فوراً ثم نحدّثها من
/// السيرفر، ونجلب المهام والمرفقات بالتوازي. فشل المهام أو المرفقات منفصل
/// عن فشل المشروع، فيظهر داخل تبويبه ولا يُسقط الصفحة.
class ProjectDetailsCubit extends Cubit<ProjectDetailsState> {
  ProjectDetailsCubit({
    required this.projectId,
    required Project? initial,
    required GetProjectUseCase getProject,
    required GetProjectTasksUseCase getTasks,
    required GetProjectAttachmentsUseCase getAttachments,
    required DeleteProjectUseCase deleteProject,
    required DataChangeBus changes,
  })  : _getProject = getProject,
        _getTasks = getTasks,
        _getAttachments = getAttachments,
        _deleteProject = deleteProject,
        super(
          initial == null
              ? const ProjectDetailsLoading()
              : ProjectDetailsLoaded(project: initial, isRefreshing: true),
        ) {
    // مهمة أُنشئت/عُدّلت/حُذفت (مثلاً من هذه الصفحة): نحدّث مهام المشروع بصمت.
    _changesSubscription = changes.stream.listen((change) {
      if (change == DataChange.tasks && state is ProjectDetailsLoaded) {
        unawaited(refreshTasks());
      }
    });
  }

  StreamSubscription<DataChange>? _changesSubscription;

  final int projectId;
  final GetProjectUseCase _getProject;
  final GetProjectTasksUseCase _getTasks;
  final GetProjectAttachmentsUseCase _getAttachments;
  final DeleteProjectUseCase _deleteProject;

  /// تحميل أولي، أو إعادة محاولة بعد فشل، أو سحب للتحديث.
  Future<void> load() async {
    final before = state;
    if (before is ProjectDetailsFailed) {
      emit(const ProjectDetailsLoading());
    } else if (before is ProjectDetailsLoaded) {
      // نُبقي المهام والمرفقات القديمة ظاهرة أثناء التحديث.
      emit(
        before.copyWith(
          isRefreshing: true,
          clearTasksFailure: true,
          clearAttachmentsFailure: true,
        ),
      );
    }

    // الطلبات الثلاثة تبدأ معاً، ثم ننتظر كلاً منها.
    final projectFuture = _getProject(projectId);
    final tasksFuture = _getTasks(projectId);
    final attachmentsFuture = _getAttachments(projectId);

    final projectResult = await projectFuture;
    if (isClosed) {
      return;
    }
    projectResult.fold(
      (failure) {
        final current = state;
        if (current is ProjectDetailsLoaded) {
          emit(
            current.copyWith(
              isRefreshing: false,
              refreshFailure: failure,
              failureTick: current.failureTick + 1,
            ),
          );
        } else {
          emit(ProjectDetailsFailed(failure));
        }
      },
      (project) {
        final current = state;
        emit(
          current is ProjectDetailsLoaded
              ? current.copyWith(project: project, isRefreshing: false)
              : ProjectDetailsLoaded(project: project),
        );
      },
    );

    await Future.wait([
      _applyTasks(tasksFuture),
      _applyAttachments(attachmentsFuture),
    ]);
  }

  /// يحذف المشروع. null = نجح، وإلا سبب الفشل.
  Future<Failure?> delete() async {
    final result = await _deleteProject(projectId);
    return result.fold<Failure?>((failure) => failure, (_) => null);
  }

  /// إعادة جلب المهام وحدها بعد فشلها.
  Future<void> retryTasks() async {
    final current = state;
    if (current is! ProjectDetailsLoaded) {
      return;
    }
    emit(current.copyWith(clearTasks: true, clearTasksFailure: true));
    await _applyTasks(_getTasks(projectId));
  }

  /// تحديث صامت للمهام (تبقى القديمة ظاهرة حتى تصل الجديدة).
  Future<void> refreshTasks() => _applyTasks(_getTasks(projectId));

  /// إعادة جلب المرفقات وحدها بعد فشلها.
  Future<void> retryAttachments() async {
    final current = state;
    if (current is! ProjectDetailsLoaded) {
      return;
    }
    emit(
      current.copyWith(clearAttachments: true, clearAttachmentsFailure: true),
    );
    await _applyAttachments(_getAttachments(projectId));
  }

  Future<void> _applyTasks(Future<Result<List<ProjectTask>>> future) async {
    final result = await future;
    if (isClosed) {
      return;
    }
    final current = state;
    if (current is! ProjectDetailsLoaded) {
      // فشل المشروع نفسه: لا صفحة لنعرض مهامها.
      return;
    }
    result.fold(
      (failure) => emit(current.copyWith(tasksFailure: failure)),
      (tasks) => emit(current.copyWith(tasks: tasks, clearTasksFailure: true)),
    );
  }

  Future<void> _applyAttachments(
    Future<Result<List<ProjectAttachment>>> future,
  ) async {
    final result = await future;
    if (isClosed) {
      return;
    }
    final current = state;
    if (current is! ProjectDetailsLoaded) {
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
