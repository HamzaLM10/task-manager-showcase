import 'package:equatable/equatable.dart';

class AuditLogActor extends Equatable {
  const AuditLogActor({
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

/// تغيير واحد داخل سجل. الـ API لا يوثّق شكل `changes`، لذلك يُحوَّل في الـ
/// mapper إلى هذا الشكل الموحّد: [field] اسم الحقل (قد يكون فارغاً)، و
/// [oldValue] / [newValue] مع علمين لأن null قيمة صحيحة (حقل مُسح مثلاً).
class AuditChange extends Equatable {
  const AuditChange({
    required this.field,
    this.oldValue,
    this.newValue,
    this.hasOld = false,
    this.hasNew = false,
  });

  final String field;
  final Object? oldValue;
  final Object? newValue;
  final bool hasOld;
  final bool hasNew;

  /// قبل وبعد معاً (تعديل حقل)، وإلا قيمة واحدة فقط.
  bool get isDiff => hasOld && hasNew;

  @override
  List<Object?> get props => [field, oldValue, newValue, hasOld, hasNew];
}

class AuditLog extends Equatable {
  const AuditLog({
    this.actor,
    required this.actorName,
    required this.action,
    required this.subjectType,
    required this.subjectId,
    this.subjectLabel,
    this.changes = const [],
    this.createdAt,
  });

  final AuditLogActor? actor;
  final String actorName;

  /// بصيغة `subject.verb` مثل project.created.
  final String action;
  final String subjectType;
  final int subjectId;
  final String? subjectLabel;
  final List<AuditChange> changes;

  /// بتوقيت الجهاز.
  final DateTime? createdAt;

  @override
  List<Object?> get props => [
        actor,
        actorName,
        action,
        subjectType,
        subjectId,
        subjectLabel,
        changes,
        createdAt,
      ];
}

/// فلاتر القائمة. التاريخان يُرسلان كيوم فقط (yyyy-MM-dd).
class AuditLogFilter extends Equatable {
  const AuditLogFilter({
    this.action,
    this.subjectType,
    this.dateFrom,
    this.dateTo,
  });

  final String? action;
  final String? subjectType;
  final DateTime? dateFrom;
  final DateTime? dateTo;

  bool get isActive =>
      action != null ||
      subjectType != null ||
      dateFrom != null ||
      dateTo != null;

  @override
  List<Object?> get props => [action, subjectType, dateFrom, dateTo];
}

class AuditLogsPage extends Equatable {
  const AuditLogsPage({required this.logs, required this.hasMore});

  final List<AuditLog> logs;
  final bool hasMore;

  @override
  List<Object?> get props => [logs, hasMore];
}
