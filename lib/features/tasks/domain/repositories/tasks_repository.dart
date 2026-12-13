import '../../../../core/error/result.dart';
import '../../../projects/domain/entities/project.dart';
import '../entities/task.dart';
import '../entities/task_draft.dart';
import '../entities/task_filter.dart';

abstract class TasksRepository {
  /// آخر قائمة كاملة (بلا بحث أو فلتر) من المهام المستقلة المحفوظة محلياً،
  /// أو null.
  Future<List<Task>?> getCachedTasks();

  /// المهام المستقلة فقط (التي ليس لها مشروع). تُجلب من السيرفر؛ عند انقطاع
  /// الاتصال تُعاد نتيجة الكاش مفلترة بنفس البحث والفلتر إن وُجد كاش.
  Future<Result<List<Task>>> getTasks({
    String? search,
    TaskFilter filter = const TaskFilter(),
  });

  /// تفاصيل مهمة (مع مسؤوليها وحالة كل منهم ومرفقاتها).
  Future<Result<Task>> getTask(int id);

  /// كل مرفقات المهمة (GET /tasks/{id}/all-attachments).
  Future<Result<List<ProjectAttachment>>> getTaskAttachments(int id);

  /// ينشئ مهمة: مستقلة إن كان [projectId] null، وإلا داخل ذلك المشروع.
  Future<Result<Task>> createTask(TaskDraft draft, {int? projectId});

  Future<Result<Task>> updateTask(int id, TaskDraft draft);

  Future<Result<void>> deleteTask(int id);
}
