import '../../../../core/error/failures.dart';
import '../../../../core/events/data_change_bus.dart';
import '../../../projects/data/mappers/projects_mappers.dart';
import '../../../projects/domain/entities/project.dart';
import '../../../../core/error/result.dart';
import '../../domain/entities/task.dart';
import '../../domain/entities/task_draft.dart';
import '../../domain/entities/task_filter.dart';
import '../../domain/repositories/tasks_repository.dart';
import '../datasources/tasks_local_data_source.dart';
import '../datasources/tasks_remote_data_source.dart';
import '../mappers/tasks_mappers.dart';

class TasksRepositoryImpl implements TasksRepository {
  const TasksRepositoryImpl({
    required TasksRemoteDataSource remote,
    required TasksLocalDataSource local,
    required DataChangeBus changes,
  })  : _remote = remote,
        _local = local,
        _changes = changes;

  final TasksRemoteDataSource _remote;
  final TasksLocalDataSource _local;
  final DataChangeBus _changes;

  /// المهمة المستقلة = بلا مشروع. مهام المشاريع تُعرض داخل مشاريعها فقط.
  static bool _isStandalone(Map<String, dynamic> json) =>
      json['project'] == null;

  @override
  Future<List<Task>?> getCachedTasks() async {
    try {
      final rows = await _local.read();
      if (rows.isEmpty) {
        return null;
      }
      return [for (final json in rows) parseTask(json)];
    } catch (_) {
      // كاش تالف: نتعامل معه كأنه غير موجود.
      return null;
    }
  }

  @override
  Future<Result<List<Task>>> getTasks({
    String? search,
    TaskFilter filter = const TaskFilter(),
  }) async {
    final query = (search ?? '').trim();

    final result = await guardResult<List<Task>>(() async {
      final all = await _remote.fetchTasks(search: query);
      final rows = all.where(_isStandalone).toList();

      // نحفظ القائمة الكاملة فقط (بلا بحث)، وليس نتائج بحث أو فلتر.
      if (query.isEmpty) {
        try {
          await _local.saveAll(rows);
        } catch (_) {
          // الكاش تحسين فقط.
        }
      }
      return filter.apply([for (final json in rows) parseTask(json)]);
    });

    if (result is Err<List<Task>> && result.failure is NetworkFailure) {
      final offline = await _readOffline(query, filter);
      if (offline != null) {
        return Success<List<Task>>(offline);
      }
    }
    return result;
  }

  /// عند انقطاع الاتصال: نعيد الكاش مفلتراً بنفس البحث والفلتر. null إذا لم
  /// يوجد كاش أصلاً (فيظهر خطأ الشبكة).
  Future<List<Task>?> _readOffline(String query, TaskFilter filter) async {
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
      return filter.apply([for (final json in rows) parseTask(json)]);
    } catch (_) {
      return null;
    }
  }

  @override
  Future<Result<Task>> getTask(int id) {
    return guardResult<Task>(() async => parseTask(await _remote.fetchTask(id)));
  }

  @override
  Future<Result<List<ProjectAttachment>>> getTaskAttachments(int id) {
    return guardResult<List<ProjectAttachment>>(() async {
      final rows = await _remote.fetchTaskAttachments(id);
      return [
        for (final json in rows)
          if (parseProjectAttachment(json) case final attachment?) attachment,
      ];
    });
  }

  @override
  Future<Result<Task>> createTask(TaskDraft draft, {int? projectId}) async {
    final result = await guardResult<Task>(() async {
      return parseTask(await _remote.createTask(draft, projectId: projectId));
    });
    _announceIfSuccess(result);
    return result;
  }

  @override
  Future<Result<Task>> updateTask(int id, TaskDraft draft) async {
    final result = await guardResult<Task>(() async {
      return parseTask(await _remote.updateTask(id, draft));
    });
    _announceIfSuccess(result);
    return result;
  }

  @override
  Future<Result<void>> deleteTask(int id) async {
    final result = await guardResult<void>(() => _remote.deleteTask(id));
    _announceIfSuccess(result);
    return result;
  }

  /// بعد أي كتابة ناجحة نُعلن التغيير ليُعيد المستمعون (قائمة المهام،
  /// مهام المشروع، الرئيسية) جلب بياناتهم، فيتجدد الكاش معهم.
  void _announceIfSuccess<T>(Result<T> result) {
    if (result is Success<T>) {
      _changes.notify(DataChange.tasks);
    }
  }
}
