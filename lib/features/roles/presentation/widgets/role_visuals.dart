import 'package:flutter/material.dart';

import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/permission_catalog.dart';

/// نص الصلاحية: ترجمة محلية للأكواد المعروفة، وإلا نص السيرفر (عربي فقط).
String permissionLabel(AppLocalizations l10n, PermissionItem item) {
  return _knownPermission(l10n, item.code) ?? item.label;
}

/// نص صلاحية من كودها فقط (للمراجعة): يستعمل الكتالوج إن توفر.
String permissionLabelByCode(
  AppLocalizations l10n,
  String code,
  PermissionCatalog? catalog,
) {
  final known = _knownPermission(l10n, code);
  if (known != null) {
    return known;
  }
  return catalog?.find(code)?.label ?? code;
}

String? _knownPermission(AppLocalizations l10n, String code) {
  return switch (code) {
    'roles.view' => l10n.permRolesView,
    'roles.manage' => l10n.permRolesManage,
    'roles.assign' => l10n.permRolesAssign,
    'projects.view_all' => l10n.permProjectsViewAll,
    'projects.view_subordinates' => l10n.permProjectsViewSubordinates,
    'projects.create' => l10n.permProjectsCreate,
    'projects.update' => l10n.permProjectsUpdate,
    'projects.delete' => l10n.permProjectsDelete,
    'tasks.view_all' => l10n.permTasksViewAll,
    'tasks.view_subordinates' => l10n.permTasksViewSubordinates,
    'tasks.create' => l10n.permTasksCreate,
    'tasks.update' => l10n.permTasksUpdate,
    'tasks.delete' => l10n.permTasksDelete,
    'tasks.change_status' => l10n.permTasksChangeStatus,
    'work_reports.view_all' => l10n.permWorkReportsViewAll,
    'work_reports.view_subordinates' => l10n.permWorkReportsViewSubordinates,
    'ticket_requests.manage' => l10n.permTicketRequestsManage,
    'ticket_requests.view_subordinates' => l10n.permTicketRequestsViewSubordinates,
    'announcements.manage' => l10n.permAnnouncementsManage,
    'shared_documents.manage' => l10n.permSharedDocumentsManage,
    'archive.view' => l10n.permArchiveView,
    'archive.download' => l10n.permArchiveDownload,
    'archive.create' => l10n.permArchiveCreate,
    'archive.update' => l10n.permArchiveUpdate,
    'archive.delete' => l10n.permArchiveDelete,
    'archive.categories.manage' => l10n.permArchiveCategoriesManage,
    'archive.reminders.receive' => l10n.permArchiveRemindersReceive,
    'platforms.manage' => l10n.permPlatformsManage,
    'users.view' => l10n.permUsersView,
    'users.manage' => l10n.permUsersManage,
    'users.invite' => l10n.permUsersInvite,
    'positions.manage' => l10n.permPositionsManage,
    'dashboard.view' => l10n.permDashboardView,
    'audit_logs.view' => l10n.permAuditLogsView,
    'comments.moderate' => l10n.permCommentsModerate,    _ => null,
  };
}

String groupLabel(AppLocalizations l10n, PermissionGroup group) {
  final known = switch (group.feature) {
    null => l10n.permGroupGeneral,
    'projects' => l10n.permGroupProjects,
    'tasks' => l10n.permGroupTasks,
    'work_reports' => l10n.permGroupWorkReports,
    'ticket_requests' => l10n.permGroupTicketRequests,
    'announcements' => l10n.permGroupAnnouncements,
    'shared_documents' => l10n.permGroupSharedDocuments,
    'archive' || 'electronic_archive' => l10n.permGroupArchive,
    'platforms' => l10n.permGroupPlatforms,
    'dashboard' => l10n.permGroupDashboard,
    'audit_logs' => l10n.permGroupAuditLogs,    _ => null,
  };
  return known ?? group.label;
}

IconData featureIcon(String? feature) {
  return switch (feature) {
    null => Icons.settings_rounded,
    'projects' => Icons.folder_rounded,
    'tasks' => Icons.task_alt_rounded,
    'work_reports' => Icons.bar_chart_rounded,
    'ticket_requests' => Icons.inbox_rounded,
    'announcements' => Icons.campaign_rounded,
    'shared_documents' => Icons.folder_copy_rounded,
    'archive' || 'electronic_archive' => Icons.archive_rounded,
    'platforms' => Icons.public_rounded,
    'dashboard' => Icons.dashboard_rounded,
    'audit_logs' => Icons.history_rounded,
    _ => Icons.shield_rounded,
  };
}
