import 'package:equatable/equatable.dart';

import '../../../../core/files/picked_attachment.dart';
import 'project_enums.dart';

/// ما يُدخله المستخدم في نموذج المشروع (إنشاء أو تعديل).
class ProjectDraft extends Equatable {
  const ProjectDraft({
    required this.name,
    required this.priority,
    required this.status,
    required this.startDate,
    required this.endDate,
    this.description = '',
    this.developerIds = const [],
    this.newFiles = const [],
    this.deleteAttachmentIds = const [],
  });

  final String name;
  final String description;
  final ProjectPriority priority;
  final ProjectStatus status;
  final DateTime startDate;
  final DateTime endDate;
  final List<int> developerIds;

  /// ملفات جديدة تُرفع مع الحفظ.
  final List<PickedAttachment> newFiles;

  /// مرفقات موجودة يُطلب حذفها (التعديل فقط).
  final List<int> deleteAttachmentIds;

  @override
  List<Object?> get props => [
        name,
        description,
        priority,
        status,
        startDate,
        endDate,
        developerIds,
        newFiles,
        deleteAttachmentIds,
      ];
}
