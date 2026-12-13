import 'package:equatable/equatable.dart';

import '../../../projects/domain/entities/project.dart';

/// كاتب التقرير (الموظف).
class ReportAuthor extends Equatable {
  const ReportAuthor({
    required this.id,
    required this.name,
    this.avatarUrl,
    this.positionName,
  });

  final int id;
  final String name;
  final String? avatarUrl;
  final String? positionName;

  @override
  List<Object?> get props => [id, name, avatarUrl, positionName];
}

/// مشروع أو مهمة مرتبطة بالتقرير، مع ما كتبه الموظف عنها داخل التقرير
/// ([note]، قد تكون فارغة). [title] هو اسم المشروع أو عنوان المهمة.
class ReportContext extends Equatable {
  const ReportContext({
    required this.id,
    required this.title,
    this.note,
  });

  final int id;
  final String title;
  final String? note;

  bool get hasNote => (note ?? '').trim().isNotEmpty;

  @override
  List<Object?> get props => [id, title, note];
}

/// تقرير عمل لموظف. إن لم يرتبط بمشروع أو مهمة فهو "تقرير عام" ([isGeneral]).
class WorkReport extends Equatable {
  const WorkReport({
    required this.id,
    required this.author,
    this.status = '',
    this.description,
    this.createdAt,
    this.updatedAt,
    this.submittedAt,
    this.projects = const [],
    this.tasks = const [],
    this.attachments = const [],
  });

  final int id;
  final ReportAuthor author;

  /// قيمة status كما يعيدها الـ API (نص حر غير موثّق القيم).
  final String status;
  final String? description;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final DateTime? submittedAt;
  final List<ReportContext> projects;
  final List<ReportContext> tasks;
  final List<ProjectAttachment> attachments;

  bool get isGeneral => projects.isEmpty && tasks.isEmpty;

  bool get isDraft => status.toLowerCase() == 'draft';

  @override
  List<Object?> get props => [
        id,
        author,
        status,
        description,
        createdAt,
        updatedAt,
        submittedAt,
        projects,
        tasks,
        attachments,
      ];
}
