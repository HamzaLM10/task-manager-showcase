import '../../../../core/error/failures.dart';
import '../../../../core/events/data_change_bus.dart';
import '../../../../core/error/result.dart';
import '../../domain/entities/project.dart';
import '../../domain/entities/project_draft.dart';
import '../../domain/entities/project_filter.dart';
import '../../domain/entities/project_task.dart';
import '../../domain/repositories/projects_repository.dart';
import '../datasources/projects_local_data_source.dart';
import '../datasources/projects_remote_data_source.dart';
import '../mappers/projects_mappers.dart';

class ProjectsRepositoryImpl implements ProjectsRepository {
  const ProjectsRepositoryImpl({
    required ProjectsRemoteDataSource remote,
    required ProjectsLocalDataSource local,
    required DataChangeBus changes,
  })  : _remote = remote,
        _local = local,
        _changes = changes;

  final ProjectsRemoteDataSource _remote;
  final ProjectsLocalDataSource _local;
  final DataChangeBus _changes;

  @override
  Future<List<Project>?> getCachedProjects() async {
    try {
      final rows = await _local.read();
      if (rows.isEmpty) {
        return null;
      }
      return [for (final json in rows) parseProject(json)];
    } catch (_) {
      // كاش تالف: نتعامل معه كأنه غير موجود.
      return null;
    }
  }

  @override
  Future<Result<List<Project>>> getProjects({
    String? search,
    ProjectFilter filter = const ProjectFilter(),
  }) async {
    final query = (search ?? '').trim();

    final result = await guardResult<List<Project>>(() async {
      // نرسل للسيرفر البحث فقط. الحالة والأولوية والتاريخ نطبّقها محلياً
      // (انظر ProjectFilter.matches) لأن الـ spec لا يوثّق دلالتها بدقة.
      final rows = await _remote.fetchProjects(search: query);

      // نحفظ القائمة الكاملة فقط (بلا بحث)، وليس نتائج بحث أو فلتر.
      if (query.isEmpty) {
        try {
          await _local.saveAll(rows);
        } catch (_) {
          // الكاش تحسين فقط.
        }
      }
      return filter.apply([for (final json in rows) parseProject(json)]);
    });

    if (result is Err<List<Project>> && result.failure is NetworkFailure) {
      final offline = await _readOffline(query, filter);
      if (offline != null) {
        return Success<List<Project>>(offline);
      }
    }
    return result;
  }

  @override
  Future<Result<Project>> getProject(int id) async {
    final result = await guardResult<Project>(() async {
      return parseProject(await _remote.fetchProject(id));
    });

    if (result is Err<Project> && result.failure is NetworkFailure) {
      final cached = await _readCachedProject(id);
      if (cached != null) {
        return Success<Project>(cached);
      }
    }
    return result;
  }

  @override
  Future<Result<List<ProjectTask>>> getProjectTasks(int id) {
    return guardResult<List<ProjectTask>>(() async {
      final rows = await _remote.fetchProjectTasks(id);
      return [for (final json in rows) parseProjectTask(json)];
    });
  }

  @override
  Future<Result<List<ProjectAttachment>>> getProjectAttachments(int id) async {
    final result = await guardResult<List<ProjectAttachment>>(() async {
      final rows = await _remote.fetchProjectAttachments(id);
      return [
        for (final json in rows)
          if (parseProjectAttachment(json) case final attachment?) attachment,
      ];
    });

    if (result is Err<List<ProjectAttachment>> &&
        result.failure is NetworkFailure) {
      final cached = await _readCachedProject(id);
      if (cached != null) {
        return Success<List<ProjectAttachment>>(cached.attachments);
      }
    }
    return result;
  }

  @override
  Future<Result<Project>> createProject(ProjectDraft draft) async {
    final result = await guardResult<Project>(() async {
      return parseProject(await _remote.createProject(draft));
    });
    _announceIfSuccess(result);
    return result;
  }

  @override
  Future<Result<Project>> updateProject(int id, ProjectDraft draft) async {
    final result = await guardResult<Project>(() async {
      return parseProject(await _remote.updateProject(id, draft));
    });
    _announceIfSuccess(result);
    return result;
  }

  @override
  Future<Result<void>> deleteProject(int id) async {
    final result = await guardResult<void>(() => _remote.deleteProject(id));
    _announceIfSuccess(result);
    return result;
  }

  /// بعد أي كتابة ناجحة نُعلن التغيير ليُعيد
  /// المستمعون (قائمة المشاريع، الرئيسية) جلب بياناتهم، فيتجدد الكاش معهم.
  void _announceIfSuccess<T>(Result<T> result) {
    if (result is Success<T>) {
      _changes.notify(DataChange.projects);
    }
  }

  Future<Project?> _readCachedProject(int id) async {
    try {
      final rows = await _local.read();
      for (final json in rows) {
        if (json['id'] == id) {
          return parseProject(json);
        }
      }
      return null;
    } catch (_) {
      return null;
    }
  }

  /// عند انقطاع الاتصال: نعيد الكاش مفلتراً بنفس البحث والفلتر.
  /// null إذا لم يوجد كاش أصلاً (فيظهر خطأ الشبكة).
  Future<List<Project>?> _readOffline(
    String query,
    ProjectFilter filter,
  ) async {
    try {
      final all = await _local.read();
      if (all.isEmpty) {
        return null;
      }
      final rows = await _local.read(
        search: query,
        status: filter.status?.apiValue,
        priority: filter.priority?.apiValue,
      );
      return filter.apply([for (final json in rows) parseProject(json)]);
    } catch (_) {
      return null;
    }
  }
}
