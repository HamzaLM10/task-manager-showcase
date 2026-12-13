import 'package:flutter/material.dart';
import 'package:intl/intl.dart' hide TextDirection;

import '../../../../core/theme/app_colors.dart';
import '../../../../l10n/app_localizations.dart';

/// الأنواع التي يراها مدير الشركة (الأنواع الإدارية للمنصة مستبعدة).
const List<String> auditSubjects = [
  'project',
  'task',
  'work_report',
  'ticket_request',
  'announcement',
  'shared_document',
  'archive_document',
  'archive_category',
  'platform_account',
  'tenant',
  'user',
  'role',
];

/// أحداث الشركة فقط. أحداث المنصة (الباقات والدفع وإعدادات التجربة...) تخص
/// الـ Super Admin ولا تظهر للمدير، فلا معنى لعرضها في الفلتر.
const List<String> auditActions = [
  'project.created',
  'project.updated',
  'project.deleted',
  'project.assigned_employees_changed',
  'task.created',
  'task.updated',
  'task.deleted',
  'task.assigned_employees_changed',
  'task.overall_status_changed',
  'task.employee_assignment_status_changed',
  'work_report.created',
  'work_report.updated',
  'work_report.contexts_changed',
  'work_report.attachments_added',
  'work_report.attachment_deleted',
  'ticket_request.created',
  'ticket_request.approved',
  'ticket_request.rejected',
  'ticket_request.updated',
  'ticket_request.deleted',
  'ticket_request.assigned',
  'ticket_request.status_changed',
  'announcement.created',
  'announcement.updated',
  'announcement.deleted',
  'shared_document.created',
  'shared_document.updated',
  'shared_document.deleted',
  'archive_document.created',
  'archive_document.updated',
  'archive_document.file_replaced',
  'archive_document.deleted',
  'archive_document.restored',
  'archive_category.created',
  'archive_category.updated',
  'archive_category.deleted',
  'platform_account.created',
  'platform_account.updated',
  'platform_account.assigned_employees_changed',
  'tenant.updated',
  'tenant.branding_updated',
  'tenant.logo_updated',
  'user.contact_verification_requested',
  'user.contact_verified',
  'user.contact_verification_cancelled',
  'user.contact_changed',
  'user.contact_removed',
  'user.role_changed',
  'user.permissions_changed',
  'role.created',
  'role.updated',
  'role.deleted',
];

/// الأحداث المتاحة بعد اختيار نوع (كلها إن لم يُختر نوع).
List<String> auditActionsFor(String? subjectType) {
  if (subjectType == null) {
    return auditActions;
  }
  final matches = [
    for (final action in auditActions)
      if (action.startsWith('$subjectType.')) action,
  ];
  return matches.isEmpty ? auditActions : matches;
}

String _humanize(String value) {
  final words = value.replaceAll('_', ' ').replaceAll('.', ' ').trim();
  if (words.isEmpty) {
    return words;
  }
  return words[0].toUpperCase() + words.substring(1);
}

String auditSubjectLabel(AppLocalizations l10n, String type) {
  return switch (type) {
    'project' => l10n.auditSubjectProject,
    'task' => l10n.auditSubjectTask,
    'work_report' => l10n.auditSubjectWorkReport,
    'ticket_request' => l10n.auditSubjectTicketRequest,
    'announcement' => l10n.auditSubjectAnnouncement,
    'shared_document' => l10n.auditSubjectSharedDocument,
    'archive_document' => l10n.auditSubjectArchiveDocument,
    'archive_category' => l10n.auditSubjectArchiveCategory,
    'platform_account' => l10n.auditSubjectPlatformAccount,
    'tenant' => l10n.auditSubjectTenant,
    'user' => l10n.auditSubjectUser,
    'role' => l10n.auditSubjectRole,
    _ => _humanize(type),
  };
}

String _verbOf(String action) {
  final dot = action.indexOf('.');
  return dot < 0 ? action : action.substring(dot + 1);
}

/// الفعل المترجم (إنشاء، تعديل، تغيير المسؤولين...). الأكواد غير المعروفة
/// تُعرض بصيغة مقروءة بدل الكود الخام.
String auditVerbLabel(AppLocalizations l10n, String action) {
  return switch (_verbOf(action)) {
    'created' => l10n.auditVerbCreated,
    'updated' => l10n.auditVerbUpdated,
    'deleted' => l10n.auditVerbDeleted,
    'restored' => l10n.auditVerbRestored,
    'approved' => l10n.auditVerbApproved,
    'rejected' => l10n.auditVerbRejected,
    'assigned' => l10n.auditVerbAssigned,
    'status_changed' => l10n.auditVerbStatusChanged,
    'overall_status_changed' => l10n.auditVerbOverallStatusChanged,
    'employee_assignment_status_changed' =>
      l10n.auditVerbEmployeeAssignmentStatusChanged,
    'assigned_employees_changed' => l10n.auditVerbAssignedEmployeesChanged,
    'contexts_changed' => l10n.auditVerbContextsChanged,
    'attachments_added' => l10n.auditVerbAttachmentsAdded,
    'attachment_deleted' => l10n.auditVerbAttachmentDeleted,
    'file_replaced' => l10n.auditVerbFileReplaced,
    'branding_updated' => l10n.auditVerbBrandingUpdated,
    'logo_updated' => l10n.auditVerbLogoUpdated,
    'role_changed' => l10n.auditVerbRoleChanged,
    'permissions_changed' => l10n.auditVerbPermissionsChanged,
    'contact_verification_requested' =>
      l10n.auditVerbContactVerificationRequested,
    'contact_verified' => l10n.auditVerbContactVerified,
    'contact_verification_cancelled' =>
      l10n.auditVerbContactVerificationCancelled,
    'contact_changed' => l10n.auditVerbContactChanged,
    'contact_removed' => l10n.auditVerbContactRemoved,
    final other => _humanize(other),
  };
}

/// "مشروع · إنشاء" (للفلتر).
String auditActionLabel(AppLocalizations l10n, String action) {
  final dot = action.indexOf('.');
  final subject = dot < 0 ? '' : action.substring(0, dot);
  final verb = auditVerbLabel(l10n, action);
  return subject.isEmpty ? verb : '${auditSubjectLabel(l10n, subject)} · $verb';
}

/// نبرة الحدث: أخضر للإنشاء والقبول، أحمر للحذف والرفض، أزرق للتغييرات.
Color auditToneColor(AppColorTokens colors, String action) {
  final verb = _verbOf(action);
  if (verb == 'created' ||
      verb == 'approved' ||
      verb == 'restored' ||
      verb == 'contact_verified' ||
      verb == 'attachments_added') {
    return colors.success;
  }
  if (verb == 'deleted' ||
      verb == 'rejected' ||
      verb == 'attachment_deleted' ||
      verb == 'contact_removed' ||
      verb == 'contact_verification_cancelled') {
    return colors.danger;
  }
  if (verb.contains('status') ||
      verb.contains('assign') ||
      verb.contains('role') ||
      verb.contains('permission')) {
    return colors.info;
  }
  return colors.accent;
}

IconData auditToneIcon(String action) {
  final verb = _verbOf(action);
  if (verb == 'created' || verb == 'attachments_added') {
    return Icons.add_circle_outline_rounded;
  }
  if (verb == 'deleted' ||
      verb == 'attachment_deleted' ||
      verb == 'contact_removed') {
    return Icons.delete_outline_rounded;
  }
  if (verb == 'approved' || verb == 'contact_verified') {
    return Icons.check_circle_outline_rounded;
  }
  if (verb == 'rejected' || verb == 'contact_verification_cancelled') {
    return Icons.cancel_outlined;
  }
  if (verb == 'restored') {
    return Icons.restore_rounded;
  }
  if (verb.contains('assign')) {
    return Icons.group_outlined;
  }
  if (verb.contains('role') || verb.contains('permission')) {
    return Icons.admin_panel_settings_outlined;
  }
  if (verb.contains('status')) {
    return Icons.sync_alt_rounded;
  }
  return Icons.edit_outlined;
}

String auditFieldLabel(AppLocalizations l10n, String field) {
  final key = field.trim().toLowerCase();
  return switch (key) {
    'name' => l10n.auditFieldName,
    'title' => l10n.auditFieldTitle,
    'description' => l10n.auditFieldDescription,
    'body' => l10n.auditFieldBody,
    'status' => l10n.auditFieldStatus,
    'priority' => l10n.auditFieldPriority,
    'start_date' => l10n.auditFieldStartDate,
    'end_date' => l10n.auditFieldEndDate,
    'developer_ids' ||
    'assigned_developers' ||
    'assignee_ids' ||
    'assigned_employees' ||
    'employee_ids' =>
      l10n.auditFieldAssignees,
    'is_active' => l10n.auditFieldIsActive,
    'email' => l10n.auditFieldEmail,
    'phone' => l10n.auditFieldPhone,
    'position' || 'position_id' => l10n.auditFieldPosition,
    'audience' || 'recipient_mode' => l10n.auditFieldAudience,
    'role_ids' || 'roles' => l10n.auditFieldRoles,
    'permissions' => l10n.auditFieldPermissions,
    'parent_id' => l10n.auditFieldParentRole,
    'file_name' || 'original_filename' => l10n.auditFieldFileName,
    'note' || 'assignment_note' => l10n.auditFieldNote,
    'rejection_reason' => l10n.auditFieldRejectionReason,
    'project_id' || 'project' => l10n.auditSubjectProject,
    'task_id' || 'task' => l10n.auditSubjectTask,
    '' => '',
    _ => _humanize(field),
  };
}

String? _enumLabel(AppLocalizations l10n, String value) {
  return switch (value) {
    'not_started' => l10n.statusNotStarted,
    'in_progress' => l10n.statusInProgress,
    'blocked' => l10n.statusBlocked,
    'completed' => l10n.statusCompleted,
    'pending' => l10n.ticketPending,
    'approved' => l10n.ticketApproved,
    'rejected' => l10n.ticketRejected,
    'low' => l10n.priorityLow,
    'medium' => l10n.priorityMedium,
    'high' => l10n.priorityHigh,
    'urgent' => l10n.priorityUrgent,
    'all' || 'all_employees' => l10n.announcementAudienceAll,
    'selected' || 'selected_employees' => l10n.announcementAudienceSelected,
    _ => null,
  };
}

final RegExp _dateOnly = RegExp(r'^\d{4}-\d{2}-\d{2}$');
final RegExp _dateTime = RegExp(r'^\d{4}-\d{2}-\d{2}[T ]\d{2}:\d{2}');

/// نص قيمة تغيير مقروء: null → —، منطقي → نعم/لا، تواريخ بتوقيت الجهاز،
/// قيم الحالات والأولويات مترجمة، والقوائم والخرائط مختصرة.
String formatAuditValue(BuildContext context, Object? value) {
  final l10n = AppLocalizations.of(context)!;
  final locale = Localizations.localeOf(context).toString();

  if (value == null) {
    return '—';
  }
  if (value is bool) {
    return value ? l10n.auditValueYes : l10n.auditValueNo;
  }
  if (value is num) {
    return '$value';
  }
  if (value is String) {
    final text = value.trim();
    if (text.isEmpty) {
      return '—';
    }
    final label = _enumLabel(l10n, text);
    if (label != null) {
      return label;
    }
    if (_dateOnly.hasMatch(text)) {
      final parsed = DateTime.tryParse(text);
      if (parsed != null) {
        return DateFormat.yMMMd(locale).format(parsed);
      }
    }
    if (_dateTime.hasMatch(text)) {
      final parsed = DateTime.tryParse(text);
      if (parsed != null) {
        final local = parsed.isUtc ? parsed.toLocal() : parsed;
        return DateFormat.yMMMd(locale).add_jm().format(local);
      }
    }
    return text;
  }
  if (value is List) {
    if (value.isEmpty) {
      return '—';
    }
    return value.map((item) => formatAuditValue(context, item)).join('، ');
  }
  if (value is Map) {
    // صندوق قيمة {new: x} يصل أحياناً داخل قائمة: نعرض القيمة وحدها.
    if (value.length == 1 && const {'new', 'old', 'value'}.contains('${value.keys.first}')) {
      return formatAuditValue(context, value.values.first);
    }
    // كائن مرتبط (موظف، مشروع...): الاسم أو العنوان يكفي.
    for (final key in const ['name', 'title', 'label']) {
      final named = value[key];
      if (named is String && named.trim().isNotEmpty) {
        return named;
      }
    }
    return value.entries
        .map((e) => '${auditFieldLabel(l10n, '${e.key}')}: '
            '${formatAuditValue(context, e.value)}')
        .join('، ');
  }
  return value.toString();
}

String formatAuditDateTime(BuildContext context, DateTime? date) {
  if (date == null) {
    return '—';
  }
  final locale = Localizations.localeOf(context).toString();
  return DateFormat.yMMMd(locale).add_jm().format(date);
}
