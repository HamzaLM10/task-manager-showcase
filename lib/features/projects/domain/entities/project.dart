import 'package:equatable/equatable.dart';

import 'project_enums.dart';

/// شخص مرتبط بالمشروع (المنشئ أو مطوّر معيّن).
class ProjectPerson extends Equatable {
  const ProjectPerson({
    required this.id,
    required this.name,
    this.avatarUrl,
    this.positionName,
  });

  final int id;
  final String name;
  final String? avatarUrl;

  /// اسم المسمى الوظيفي إن كان للشخص مسمى.
  final String? positionName;

  @override
  List<Object?> get props => [id, name, avatarUrl, positionName];
}

/// مرفق مشروع كما يعيده الـ API. [source] يخبر من أين جاء المرفق
/// (المشروع نفسه أو إحدى مهامه) وقيمه غير موثّقة، فنحتفظ به نصاً.
class ProjectAttachment extends Equatable {
  const ProjectAttachment({
    required this.id,
    required this.fileName,
    required this.fileUrl,
    required this.size,
    this.mimeType,
    this.source,
  });

  final int id;
  final String fileName;
  final String fileUrl;

  /// الحجم بالبايت.
  final int size;
  final String? mimeType;
  final String? source;

  bool get isImage => (mimeType ?? '').startsWith('image/');

  @override
  List<Object?> get props => [id, fileName, fileUrl, size, mimeType, source];
}

class Project extends Equatable {
  const Project({
    required this.id,
    required this.name,
    required this.priority,
    required this.status,
    this.description,
    this.startDate,
    this.endDate,
    this.creator,
    this.developers = const [],
    this.attachments = const [],
  });

  final int id;
  final String name;
  final String? description;
  final ProjectPriority priority;
  final ProjectStatus status;
  final DateTime? startDate;
  final DateTime? endDate;
  final ProjectPerson? creator;
  final List<ProjectPerson> developers;
  final List<ProjectAttachment> attachments;

  /// نسبة الإنجاز من 0 إلى 1. الـ API لا يوفّر نسبة مهام، لذلك نحسب نسبة
  /// الزمن المنقضي بين تاريخ البداية والنهاية (نفس ما يعرضه موقع الويب).
  /// المشروع المكتمل 100%.
  double progressAt(DateTime now) {
    if (status == ProjectStatus.completed) {
      return 1;
    }
    final start = startDate;
    final end = endDate;
    if (start == null || end == null) {
      return 0;
    }
    final totalMinutes = end.difference(start).inMinutes;
    if (totalMinutes <= 0) {
      return now.isBefore(end) ? 0 : 1;
    }
    final elapsedMinutes = now.difference(start).inMinutes;
    return (elapsedMinutes / totalMinutes).clamp(0.0, 1.0).toDouble();
  }

  /// عدد الأيام التقويمية المتبقية حتى تاريخ النهاية (سالب إذا انتهى).
  /// null إذا لم يكن للمشروع تاريخ نهاية.
  int? daysLeftAt(DateTime now) {
    final end = endDate;
    if (end == null) {
      return null;
    }
    final endDay = DateTime(end.year, end.month, end.day);
    final today = DateTime(now.year, now.month, now.day);
    // الساعات / 24 مع التقريب تتجاوز فرق ساعة التوقيت الصيفي.
    return (endDay.difference(today).inHours / 24).round();
  }

  /// متأخر: لم يكتمل ومضى يوم نهايته. تُحسب محلياً لأن الـ API لا يعرف
  /// حالة "متأخر".
  bool isOverdueAt(DateTime now) {
    if (status == ProjectStatus.completed) {
      return false;
    }
    final left = daysLeftAt(now);
    return left != null && left < 0;
  }

  @override
  List<Object?> get props => [
        id,
        name,
        description,
        priority,
        status,
        startDate,
        endDate,
        creator,
        developers,
        attachments,
      ];
}
