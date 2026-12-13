import 'package:equatable/equatable.dart';

import '../../../../core/files/picked_attachment.dart';
import '../../../projects/domain/entities/project_enums.dart';

/// ما يُدخله المستخدم في نموذج المهمة (إنشاء أو تعديل). لا تحتوي حالة: السيرفر
/// يرفض حقل status (تبدأ المهمة تلقائياً وتتبع تقدّم المسؤولين).
class TaskDraft extends Equatable {
  const TaskDraft({
    required this.title,
    required this.priority,
    required this.startDate,
    required this.endDate,
    required this.developerIds,
    this.description = '',
    this.newFiles = const [],
    this.deleteAttachmentIds = const [],
  });

  final String title;
  final String description;
  final ProjectPriority priority;
  final DateTime startDate;
  final DateTime endDate;

  /// إجباري في الـ API: موظف واحد على الأقل.
  final List<int> developerIds;

  /// ملفات جديدة تُرفع مع الحفظ.
  final List<PickedAttachment> newFiles;

  /// مرفقات موجودة يُطلب حذفها (التعديل فقط).
  final List<int> deleteAttachmentIds;

  @override
  List<Object?> get props => [
        title,
        description,
        priority,
        startDate,
        endDate,
        developerIds,
        newFiles,
        deleteAttachmentIds,
      ];
}
