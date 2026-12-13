import '../../../../core/error/result.dart';
import '../entities/project.dart';
import '../entities/project_draft.dart';
import '../entities/project_filter.dart';
import '../entities/project_task.dart';

abstract class ProjectsRepository {
  /// آخر قائمة كاملة (بلا بحث أو فلتر) محفوظة محلياً، أو null.
  Future<List<Project>?> getCachedProjects();

  /// تجلب من السيرفر. عند انقطاع الاتصال تُرجع نتيجة الكاش المحلي مفلترة
  /// بنفس البحث والفلتر إن وُجد كاش.
  Future<Result<List<Project>>> getProjects({
    String? search,
    ProjectFilter filter = const ProjectFilter(),
  });

  /// مشروع واحد من السيرفر (مع مرفقاته). عند انقطاع الاتصال تُرجع نسخته من
  /// الكاش المحلي إن وُجدت.
  Future<Result<Project>> getProject(int id);

  /// مهام المشروع. لا كاش لها حالياً، فتفشل عند انقطاع الاتصال.
  Future<Result<List<ProjectTask>>> getProjectTasks(int id);

  /// كل وسائط وملفات المشروع (يشمل مرفقات مهامه). عند انقطاع الاتصال تُرجع
  /// مرفقات المشروع نفسه من الكاش إن وُجد.
  Future<Result<List<ProjectAttachment>>> getProjectAttachments(int id);

  /// ينشئ مشروعاً ويعيده كما حفظه السيرفر.
  Future<Result<Project>> createProject(ProjectDraft draft);

  /// يحدّث مشروعاً. المرفقات المطلوب حذفها داخل [draft].
  Future<Result<Project>> updateProject(int id, ProjectDraft draft);

  Future<Result<void>> deleteProject(int id);
}
