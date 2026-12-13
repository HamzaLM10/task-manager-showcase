import '../../../../core/error/result.dart';
import '../entities/project.dart';
import '../entities/project_draft.dart';
import '../entities/project_filter.dart';
import '../entities/project_task.dart';
import '../repositories/projects_repository.dart';

class GetCachedProjectsUseCase {
  const GetCachedProjectsUseCase(this._repository);

  final ProjectsRepository _repository;

  Future<List<Project>?> call() => _repository.getCachedProjects();
}

class GetProjectsUseCase {
  const GetProjectsUseCase(this._repository);

  final ProjectsRepository _repository;

  Future<Result<List<Project>>> call({
    String? search,
    ProjectFilter filter = const ProjectFilter(),
  }) {
    return _repository.getProjects(search: search, filter: filter);
  }
}

class GetProjectUseCase {
  const GetProjectUseCase(this._repository);

  final ProjectsRepository _repository;

  Future<Result<Project>> call(int id) => _repository.getProject(id);
}

class GetProjectTasksUseCase {
  const GetProjectTasksUseCase(this._repository);

  final ProjectsRepository _repository;

  Future<Result<List<ProjectTask>>> call(int id) {
    return _repository.getProjectTasks(id);
  }
}

class GetProjectAttachmentsUseCase {
  const GetProjectAttachmentsUseCase(this._repository);

  final ProjectsRepository _repository;

  Future<Result<List<ProjectAttachment>>> call(int id) {
    return _repository.getProjectAttachments(id);
  }
}

class CreateProjectUseCase {
  const CreateProjectUseCase(this._repository);

  final ProjectsRepository _repository;

  Future<Result<Project>> call(ProjectDraft draft) {
    return _repository.createProject(draft);
  }
}

class UpdateProjectUseCase {
  const UpdateProjectUseCase(this._repository);

  final ProjectsRepository _repository;

  Future<Result<Project>> call(int id, ProjectDraft draft) {
    return _repository.updateProject(id, draft);
  }
}

class DeleteProjectUseCase {
  const DeleteProjectUseCase(this._repository);

  final ProjectsRepository _repository;

  Future<Result<void>> call(int id) => _repository.deleteProject(id);
}
