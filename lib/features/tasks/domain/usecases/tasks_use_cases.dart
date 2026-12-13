import '../../../../core/error/result.dart';
import '../../../projects/domain/entities/project.dart';
import '../entities/task.dart';
import '../entities/task_draft.dart';
import '../entities/task_filter.dart';
import '../repositories/tasks_repository.dart';

class GetCachedTasksUseCase {
  const GetCachedTasksUseCase(this._repository);

  final TasksRepository _repository;

  Future<List<Task>?> call() => _repository.getCachedTasks();
}

class GetTasksUseCase {
  const GetTasksUseCase(this._repository);

  final TasksRepository _repository;

  Future<Result<List<Task>>> call({
    String? search,
    TaskFilter filter = const TaskFilter(),
  }) {
    return _repository.getTasks(search: search, filter: filter);
  }
}

class CreateTaskUseCase {
  const CreateTaskUseCase(this._repository);

  final TasksRepository _repository;

  Future<Result<Task>> call(TaskDraft draft, {int? projectId}) {
    return _repository.createTask(draft, projectId: projectId);
  }
}

class UpdateTaskUseCase {
  const UpdateTaskUseCase(this._repository);

  final TasksRepository _repository;

  Future<Result<Task>> call(int id, TaskDraft draft) {
    return _repository.updateTask(id, draft);
  }
}

class DeleteTaskUseCase {
  const DeleteTaskUseCase(this._repository);

  final TasksRepository _repository;

  Future<Result<void>> call(int id) => _repository.deleteTask(id);
}

class GetTaskUseCase {
  const GetTaskUseCase(this._repository);

  final TasksRepository _repository;

  Future<Result<Task>> call(int id) => _repository.getTask(id);
}

class GetTaskAttachmentsUseCase {
  const GetTaskAttachmentsUseCase(this._repository);

  final TasksRepository _repository;

  Future<Result<List<ProjectAttachment>>> call(int id) {
    return _repository.getTaskAttachments(id);
  }
}
