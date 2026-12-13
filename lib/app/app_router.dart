import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../features/auth/presentation/bloc/auth_bloc.dart';
import '../features/auth/presentation/pages/auth_gate.dart';
import '../features/dashboard/presentation/pages/home_page.dart';
import '../features/members/presentation/pages/members_page.dart';
import '../features/more/presentation/pages/more_page.dart';
import '../features/archive/domain/entities/archive_document.dart';
import '../features/archive/presentation/pages/archive_details_page.dart';
import '../features/archive/presentation/pages/archive_form_page.dart';
import '../features/archive/presentation/pages/archive_page.dart';
import '../features/archive/presentation/pages/archive_trash_page.dart';
import '../features/shared_documents/domain/entities/shared_document.dart';
import '../features/shared_documents/presentation/pages/shared_document_details_page.dart';
import '../features/shared_documents/presentation/pages/shared_document_form_page.dart';
import '../features/shared_documents/presentation/pages/shared_documents_page.dart';
import '../features/work_reports/domain/entities/work_report.dart';
import '../features/work_reports/presentation/pages/work_report_details_page.dart';
import '../features/work_reports/presentation/pages/work_reports_page.dart';
import '../features/audit_logs/presentation/pages/audit_logs_page.dart';
import '../features/notifications/presentation/pages/notifications_page.dart';
import '../features/projects/domain/entities/project.dart';
import '../features/projects/presentation/pages/project_details_page.dart';
import '../features/projects/presentation/pages/project_form_page.dart';
import '../features/projects/presentation/pages/projects_page.dart';
import '../features/announcements/domain/entities/announcement.dart';
import '../features/announcements/presentation/pages/announcement_details_page.dart';
import '../features/announcements/presentation/pages/announcement_form_page.dart';
import '../features/announcements/presentation/pages/announcements_page.dart';
import '../features/ticket_requests/domain/entities/ticket_request.dart';
import '../features/ticket_requests/presentation/pages/ticket_request_details_page.dart';
import '../features/ticket_requests/presentation/pages/ticket_requests_page.dart';
import '../features/roles/presentation/pages/role_details_page.dart';
import '../features/roles/presentation/pages/role_form_page.dart';
import '../features/roles/presentation/pages/roles_page.dart';
import '../features/roles/domain/entities/role.dart';
import '../features/shell/presentation/pages/app_shell_page.dart';
import '../features/tasks/domain/entities/task.dart';
import '../features/tasks/presentation/pages/task_details_page.dart';
import '../features/tasks/presentation/pages/task_form_page.dart';
import '../features/tasks/presentation/pages/tasks_page.dart';
import 'go_router_refresh_stream.dart';

class AppRoutes {
  AppRoutes._();

  static const String auth = '/auth';
  static const String home = '/home';
  static const String projects = '/projects';
  static const String tasks = '/tasks';
  static const String more = '/more';

  /// نموذج إنشاء/تعديل مشروع: صفحة كاملة فوق الشريط السفلي.
  static const String projectForm = '/project-form';

  /// نموذج إنشاء/تعديل مهمة: صفحة كاملة فوق الشريط السفلي.
  static const String taskForm = '/task-form';

  /// نموذج إنشاء/تعديل دور: صفحة كاملة فوق الشريط السفلي.
  static const String roleForm = '/role-form';

  /// الأدوار والصلاحيات: مسار فرعي داخل فرع المزيد، وتفاصيل الدور تحته.
  static const String rolesSegment = 'roles';
  static const String moreRoles = '$more/$rolesSegment';
  static const String roleIdParam = 'roleId';
  static String roleDetails(int id) => '$moreRoles/$id';

  /// التعاميم: مسار فرعي داخل فرع المزيد، وتفاصيل التعميم تحته.
  static const String announcementsSegment = 'announcements';
  static const String moreAnnouncements = '$more/$announcementsSegment';
  static const String announcementIdParam = 'announcementId';
  static String announcementDetails(int id) => '$moreAnnouncements/$id';

  /// الملفات المشتركة: مسار فرعي داخل فرع المزيد، وتفاصيل المستند تحته.
  static const String sharedDocumentsSegment = 'shared-documents';
  static const String moreSharedDocuments = '$more/$sharedDocumentsSegment';
  static const String sharedDocumentIdParam = 'documentId';
  static String sharedDocumentDetails(int id) => '$moreSharedDocuments/$id';

  /// الأرشيف الإلكتروني: مسار فرعي داخل فرع المزيد، والمحذوفات وتفاصيل المستند تحته.
  static const String archiveSegment = 'archive';
  static const String archiveTrashSegment = 'trash';
  static const String moreArchive = '$more/$archiveSegment';
  static const String moreArchiveTrash = '$moreArchive/$archiveTrashSegment';
  static const String archiveIdParam = 'archiveDocumentId';
  static String archiveDetails(int id) => '$moreArchive/$id';

  /// نموذج إضافة/تعديل مستند أرشيف: صفحة كاملة فوق الشريط السفلي.
  static const String archiveForm = '/archive-form';


  /// تقارير الموظفين: مسار فرعي داخل فرع المزيد، وتفاصيل التقرير تحته.
  static const String workReportsSegment = 'work-reports';
  static const String moreWorkReports = '$more/$workReportsSegment';
  static const String workReportIdParam = 'reportId';
  static String workReportDetails(int id) => '$moreWorkReports/$id';

  /// سجل التدقيق: مسار فرعي داخل فرع المزيد.
  static const String auditLogsSegment = 'audit-logs';
  static const String moreAuditLogs = '$more/$auditLogsSegment';

  /// نموذج رفع/تعديل مستند مشترك: صفحة كاملة فوق الشريط السفلي.
  static const String sharedDocumentForm = '/shared-document-form';

  /// طلبات الموظفين: مسار فرعي في فرعي الرئيسية والمزيد، وتفاصيل الطلب تحته.
  static const String ticketRequestsSegment = 'ticket-requests';
  static const String ticketIdParam = 'ticketId';
  static const String homeTicketRequests = '$home/$ticketRequestsSegment';
  static const String moreTicketRequests = '$more/$ticketRequestsSegment';
  static String homeTicketDetails(int id) => '$homeTicketRequests/$id';
  static String moreTicketDetails(int id) => '$moreTicketRequests/$id';

  static String homeTicketRequestsWithStatus(String? status) =>
      '$homeTicketRequests?$statusParam=${status ?? 'all'}'
      '&$nonceParam=${DateTime.now().millisecondsSinceEpoch}';

  /// نموذج نشر/تعديل تعميم: صفحة كاملة فوق الشريط السفلي.
  static const String announcementForm = '/announcement-form';

  /// معاملا فلتر الحالة القادم من الداشبورد: ?status=in_progress&t=<nonce>.
  static const String statusParam = 'status';
  static const String nonceParam = 't';

  /// اسم المسار الفرعي لصفحة الأعضاء داخل فرعي الرئيسية والمزيد.
  static const String teamSegment = 'team';
  static const String homeTeam = '$home/$teamSegment';
  static const String moreTeam = '$more/$teamSegment';

  /// صفحة الإشعارات مسار فرعي داخل كل فرع (مثل الأعضاء) فيبقى الشريط السفلي
  /// ويعيد الرجوع إلى الصفحة التي فُتحت منها. مساراتها الثابتة تُعرَّف قبل
  /// مسارات المعاملات (:projectId و :taskId) حتى لا تُفسَّر كمعامل.
  static const String notificationsSegment = 'notifications';
  static const String homeNotifications = '$home/$notificationsSegment';
  static const String projectsNotifications = '$projects/$notificationsSegment';
  static const String tasksNotifications = '$tasks/$notificationsSegment';
  static const String moreNotifications = '$more/$notificationsSegment';

  /// معامل رقم المشروع في مسار التفاصيل: /projects/:projectId.
  static const String projectIdParam = 'projectId';

  static String projectDetails(int id) => '$projects/$id';

  /// معامل رقم المهمة في مسارات التفاصيل. تُسجَّل التفاصيل كمسار فرعي داخل
  /// كل فرع (المهام، المشاريع، الرئيسية) فيعود الرجوع إلى مكان الفتح:
  /// /tasks/:taskId و /projects/:projectId/tasks/:taskId و /home/tasks/:taskId.
  static const String taskIdParam = 'taskId';
  static const String tasksSegment = 'tasks';

  static String taskDetails(int id) => '$tasks/$id';
  static String homeTaskDetails(int id) => '$home/$tasksSegment/$id';
  static String projectTaskDetails(int projectId, int taskId) =>
      '$projects/$projectId/$tasksSegment/$taskId';

  /// مسار المشاريع مع حالة مطلوبة (null = الكل). الوقت يجعل كل تنقّل فريداً
  /// فيُطبَّق الفلتر ولو ضغط المستخدم الحالة نفسها مرتين.
  static String projectsWithStatus(String? status) =>
      '$projects?$statusParam=${status ?? 'all'}'
      '&$nonceParam=${DateTime.now().millisecondsSinceEpoch}';
}

final GlobalKey<NavigatorState> _rootNavigatorKey = GlobalKey<NavigatorState>();

/// يفتح نموذج المشروع ويعيد المشروع المحفوظ (null عند الإلغاء).
Future<Project?> openProjectForm(BuildContext context, {Project? project}) {
  return context.push<Project>(AppRoutes.projectForm, extra: project);
}

/// يفتح نموذج المهمة ويعيد المهمة المحفوظة (null عند الإلغاء). بلا [args] =
/// مهمة مستقلة جديدة.
Future<Task?> openTaskForm(
  BuildContext context, {
  TaskFormArgs args = const TaskFormArgs(),
}) {
  return context.push<Task>(AppRoutes.taskForm, extra: args);
}

/// يفتح نموذج التعميم ويعيد التعميم المحفوظ (null عند الإلغاء).
Future<Announcement?> openAnnouncementForm(
  BuildContext context, {
  AnnouncementFormArgs args = const AnnouncementFormArgs(),
}) {
  return context.push<Announcement>(AppRoutes.announcementForm, extra: args);
}

/// يفتح نموذج المستند المشترك ويعيد المستند المحفوظ (null عند الإلغاء).
Future<SharedDocument?> openSharedDocumentForm(
  BuildContext context, {
  SharedDocumentFormArgs args = const SharedDocumentFormArgs(),
}) {
  return context.push<SharedDocument>(AppRoutes.sharedDocumentForm, extra: args);
}

/// يفتح نموذج مستند الأرشيف ويعيد المستند المحفوظ (null عند الإلغاء).
Future<ArchiveDocument?> openArchiveForm(
  BuildContext context, {
  ArchiveFormArgs args = const ArchiveFormArgs(),
}) {
  return context.push<ArchiveDocument>(AppRoutes.archiveForm, extra: args);
}

/// يفتح نموذج الدور ويعيد الدور المحفوظ (null عند الإلغاء).
Future<Role?> openRoleForm(
  BuildContext context, {
  RoleFormArgs args = const RoleFormArgs(),
}) {
  return context.push<Role>(AppRoutes.roleForm, extra: args);
}

/// صفحة تفاصيل مهمة تُستعمل في الفروع الثلاثة. [initial] نسخة القائمة إن
/// وُجدت لتظهر فوراً.
Widget _taskDetailsPage(BuildContext context, GoRouterState state) {
  final extra = state.extra;
  return TaskDetailsPage(
    taskId:
        int.tryParse(state.pathParameters[AppRoutes.taskIdParam] ?? '') ?? 0,
    initial: extra is Task ? extra : null,
    onEdit: (task) => openTaskForm(context, args: TaskFormArgs(task: task)),
  );
}

/// صفحة طلبات الموظفين المشتركة بين الرئيسية والمزيد.
Widget _ticketRequestsPage(
  BuildContext context,
  GoRouterState state, {
  required String listPath,
  required String Function(int id) detailsPath,
  required String notificationsPath,
}) {
  return TicketRequestsPage(
    onBack: () => _popOr(
      context,
      listPath == AppRoutes.homeTicketRequests
          ? AppRoutes.home
          : AppRoutes.more,
    ),
    onOpenTicket: (ticket) => context.go(detailsPath(ticket.id), extra: ticket),
    onOpenNotifications: () => context.go(notificationsPath),
    tabRequest: state.uri.queryParameters[AppRoutes.statusParam],
    requestNonce: state.uri.queryParameters[AppRoutes.nonceParam],
  );
}

Widget _ticketDetailsPage(
  BuildContext context,
  GoRouterState state, {
  required String listPath,
}) {
  final id =
      int.tryParse(state.pathParameters[AppRoutes.ticketIdParam] ?? '') ?? 0;
  final extra = state.extra;
  return TicketRequestDetailsPage(
    key: ValueKey(id),
    ticketId: id,
    initial: extra is TicketRequest ? extra : null,
    onBack: () => _popOr(context, listPath),
  );
}

void _popOr(BuildContext context, String fallback) {
  if (context.canPop()) {
    context.pop();
  } else {
    context.go(fallback);
  }
}

/// صفحة الإشعارات المشتركة بين الفروع. فتح مهمة أو مشروع من إشعار ينتقل إلى
/// فرعه (context.go) بلا نسخة أولية فتظهر بهيكل تحميل.
Widget _notificationsPage(BuildContext context, GoRouterState state) {
  return NotificationsPage(
    onBack: () {
      if (context.canPop()) {
        context.pop();
      } else {
        context.go(AppRoutes.home);
      }
    },
    onOpenTask: (id) => context.go(AppRoutes.taskDetails(id)),
    onOpenProject: (id) => context.go(AppRoutes.projectDetails(id)),
    onOpenTicket: (id) => context.go(
      id == null
          ? AppRoutes.homeTicketRequests
          : AppRoutes.homeTicketDetails(id),
    ),
  );
}

/// الـ router يعيش في lib/app (وليس core) لأنه يعرف الـ features.
/// الحماية: غير المسجل يُوجَّه دائماً إلى /auth، والمسجل لا يرى /auth.
/// انتهاء الجلسة أو تسجيل الخروج يغيّران حالة AuthBloc فيُعاد التوجيه تلقائياً.
GoRouter createAppRouter(AuthBloc authBloc) {
  return GoRouter(
    navigatorKey: _rootNavigatorKey,
    initialLocation: AppRoutes.home,
    refreshListenable: GoRouterRefreshStream(authBloc.stream),
    redirect: (context, state) {
      final authenticated = authBloc.state is AuthAuthenticated;
      final atAuth = state.matchedLocation == AppRoutes.auth;
      if (authenticated) {
        return atAuth ? AppRoutes.home : null;
      }
      return atAuth ? null : AppRoutes.auth;
    },
    routes: [
      GoRoute(
        path: AppRoutes.auth,
        builder: (context, state) => const AuthGate(),
      ),
      GoRoute(
        path: AppRoutes.projectForm,
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) {
          final extra = state.extra;
          return ProjectFormPage(project: extra is Project ? extra : null);
        },
      ),
      GoRoute(
        path: AppRoutes.taskForm,
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) {
          final extra = state.extra;
          return TaskFormPage(
            args: extra is TaskFormArgs ? extra : const TaskFormArgs(),
          );
        },
      ),
      GoRoute(
        path: AppRoutes.roleForm,
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) {
          final extra = state.extra;
          return RoleFormPage(
            args: extra is RoleFormArgs ? extra : const RoleFormArgs(),
          );
        },
      ),
      GoRoute(
        path: AppRoutes.announcementForm,
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) {
          final extra = state.extra;
          return AnnouncementFormPage(
            args: extra is AnnouncementFormArgs
                ? extra
                : const AnnouncementFormArgs(),
          );
        },
      ),
      GoRoute(
        path: AppRoutes.sharedDocumentForm,
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) {
          final extra = state.extra;
          return SharedDocumentFormPage(
            args: extra is SharedDocumentFormArgs
                ? extra
                : const SharedDocumentFormArgs(),
          );
        },
      ),
      GoRoute(
        path: AppRoutes.archiveForm,
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) {
          final extra = state.extra;
          return ArchiveFormPage(
            args: extra is ArchiveFormArgs ? extra : const ArchiveFormArgs(),
          );
        },
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) {
          return AppShellPage(
            navigationShell: navigationShell,
            onNewProject: () => openProjectForm(context),
            onNewTask: () => openTaskForm(context),
          );
        },
        // ترتيب الفروع يطابق AppTab في app_bottom_bar.dart.
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.home,
                builder: (context, state) => HomePage(
                  onViewAllTasks: () => context.go(AppRoutes.tasks),
                  onViewProjects: (status) =>
                      context.go(AppRoutes.projectsWithStatus(status)),
                  onViewTeam: () => context.go(AppRoutes.homeTeam),
                  onViewTickets: (status) => context.go(
                    AppRoutes.homeTicketRequestsWithStatus(status),
                  ),
                  onOpenTask: (id) =>
                      context.go(AppRoutes.homeTaskDetails(id)),
                  onOpenNotifications: () =>
                      context.go(AppRoutes.homeNotifications),
                ),
                routes: [
                  GoRoute(
                    path: AppRoutes.notificationsSegment,
                    builder: _notificationsPage,
                  ),
                  GoRoute(
                    path: '${AppRoutes.tasksSegment}/:${AppRoutes.taskIdParam}',
                    builder: _taskDetailsPage,
                  ),
                  GoRoute(
                    path: AppRoutes.ticketRequestsSegment,
                    builder: (context, state) => _ticketRequestsPage(
                      context,
                      state,
                      listPath: AppRoutes.homeTicketRequests,
                      detailsPath: AppRoutes.homeTicketDetails,
                      notificationsPath: AppRoutes.homeNotifications,
                    ),
                    routes: [
                      GoRoute(
                        path: ':${AppRoutes.ticketIdParam}',
                        builder: (context, state) => _ticketDetailsPage(
                          context,
                          state,
                          listPath: AppRoutes.homeTicketRequests,
                        ),
                      ),
                    ],
                  ),
                  // صفحة الأعضاء كمسار فرعي: يبقى تبويب الرئيسية مميّزاً
                  // ويعيد زر الرجوع إلى الرئيسية.
                  GoRoute(
                    path: AppRoutes.teamSegment,
                    builder: (context, state) => MembersPage(
                      onOpenNotifications: () =>
                          context.go(AppRoutes.homeNotifications),
                    ),
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.projects,
                builder: (context, state) => ProjectsPage(
                  statusRequest:
                      state.uri.queryParameters[AppRoutes.statusParam],
                  requestNonce: state.uri.queryParameters[AppRoutes.nonceParam],
                  onNewProject: () => openProjectForm(context),
                  onOpenNotifications: () =>
                      context.go(AppRoutes.projectsNotifications),
                  onOpenProject: (project) => context.go(
                    AppRoutes.projectDetails(project.id),
                    // نمرّر نسخة القائمة لتظهر التفاصيل فوراً.
                    extra: project,
                  ),
                ),
                routes: [
                  GoRoute(
                    path: AppRoutes.notificationsSegment,
                    builder: _notificationsPage,
                  ),
                  GoRoute(
                    path: ':${AppRoutes.projectIdParam}',
                    builder: (context, state) {
                      final extra = state.extra;
                      return ProjectDetailsPage(
                        projectId: int.tryParse(
                              state.pathParameters[AppRoutes.projectIdParam] ??
                                  '',
                            ) ??
                            0,
                        initial: extra is Project ? extra : null,
                        onEdit: (project) =>
                            openProjectForm(context, project: project),
                        onAddTask: (project) => openTaskForm(
                          context,
                          args: TaskFormArgs(
                            projectId: project.id,
                            projectName: project.name,
                          ),
                        ),
                        onOpenTask: (task) => context.go(
                          AppRoutes.projectTaskDetails(
                            int.tryParse(
                                  state.pathParameters[
                                          AppRoutes.projectIdParam] ??
                                      '',
                                ) ??
                                0,
                            task.id,
                          ),
                        ),
                      );
                    },
                    routes: [
                      GoRoute(
                        path:
                            '${AppRoutes.tasksSegment}/:${AppRoutes.taskIdParam}',
                        builder: _taskDetailsPage,
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.tasks,
                builder: (context, state) => TasksPage(
                  onOpenTask: (task) => context.go(
                    AppRoutes.taskDetails(task.id),
                    // نمرّر نسخة القائمة لتظهر التفاصيل فوراً.
                    extra: task,
                  ),
                  onNewTask: () => openTaskForm(context),
                  onOpenNotifications: () =>
                      context.go(AppRoutes.tasksNotifications),
                ),
                routes: [
                  GoRoute(
                    path: AppRoutes.notificationsSegment,
                    builder: _notificationsPage,
                  ),
                  GoRoute(
                    path: ':${AppRoutes.taskIdParam}',
                    builder: _taskDetailsPage,
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.more,
                builder: (context, state) => MorePage(
                  onOpenTeam: () => context.go(AppRoutes.moreTeam),
                  onOpenRoles: () => context.go(AppRoutes.moreRoles),
                  onOpenAnnouncements: () =>
                      context.go(AppRoutes.moreAnnouncements),
                  onOpenSharedDocuments: () =>
                      context.go(AppRoutes.moreSharedDocuments),
                  onOpenArchive: () => context.go(AppRoutes.moreArchive),
                  onOpenTicketRequests: () =>
                      context.go(AppRoutes.moreTicketRequests),
                  onOpenWorkReports: () =>
                      context.go(AppRoutes.moreWorkReports),
                  onOpenAuditLogs: () => context.go(AppRoutes.moreAuditLogs),
                  onOpenNotifications: () =>
                      context.go(AppRoutes.moreNotifications),
                ),
                routes: [
                  GoRoute(
                    path: AppRoutes.notificationsSegment,
                    builder: _notificationsPage,
                  ),
                  GoRoute(
                    path: AppRoutes.announcementsSegment,
                    builder: (context, state) => AnnouncementsPage(
                      onOpen: (announcement) => context.go(
                        AppRoutes.announcementDetails(announcement.id),
                        extra: announcement,
                      ),
                      onNew: () => openAnnouncementForm(context),
                      onOpenNotifications: () =>
                          context.go(AppRoutes.moreNotifications),
                    ),
                    routes: [
                      GoRoute(
                        path: ':${AppRoutes.announcementIdParam}',
                        builder: (context, state) {
                          final id = int.tryParse(
                                state.pathParameters[
                                        AppRoutes.announcementIdParam] ??
                                    '',
                              ) ??
                              0;
                          final extra = state.extra;
                          return AnnouncementDetailsPage(
                            key: ValueKey(id),
                            announcementId: id,
                            initial: extra is Announcement ? extra : null,
                            onEdit: (announcement) => openAnnouncementForm(
                              context,
                              args: AnnouncementFormArgs(
                                announcement: announcement,
                              ),
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                  GoRoute(
                    path: AppRoutes.sharedDocumentsSegment,
                    builder: (context, state) => SharedDocumentsPage(
                      onOpen: (document) => context.go(
                        AppRoutes.sharedDocumentDetails(document.id),
                        extra: document,
                      ),
                      onNew: () => openSharedDocumentForm(context),
                      onOpenNotifications: () =>
                          context.go(AppRoutes.moreNotifications),
                    ),
                    routes: [
                      GoRoute(
                        path: ':${AppRoutes.sharedDocumentIdParam}',
                        builder: (context, state) {
                          final id = int.tryParse(
                                state.pathParameters[
                                        AppRoutes.sharedDocumentIdParam] ??
                                    '',
                              ) ??
                              0;
                          final extra = state.extra;
                          return SharedDocumentDetailsPage(
                            key: ValueKey(id),
                            documentId: id,
                            initial: extra is SharedDocument ? extra : null,
                            onEdit: (document) => openSharedDocumentForm(
                              context,
                              args: SharedDocumentFormArgs(document: document),
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                  GoRoute(
                    path: AppRoutes.archiveSegment,
                    builder: (context, state) => ArchivePage(
                      onOpen: (document) => context.go(
                        AppRoutes.archiveDetails(document.id),
                        extra: document,
                      ),
                      onNew: () => openArchiveForm(context),
                      onOpenTrash: () => context.go(AppRoutes.moreArchiveTrash),
                      onOpenNotifications: () =>
                          context.go(AppRoutes.moreNotifications),
                    ),
                    routes: [
                      // المسار الثابت قبل مسار المعامل حتى لا يُفسَّر trash كمعرّف.
                      GoRoute(
                        path: AppRoutes.archiveTrashSegment,
                        builder: (context, state) => const ArchiveTrashPage(),
                      ),
                      GoRoute(
                        path: ':${AppRoutes.archiveIdParam}',
                        builder: (context, state) {
                          final id = int.tryParse(
                                state.pathParameters[AppRoutes.archiveIdParam] ??
                                    '',
                              ) ??
                              0;
                          final extra = state.extra;
                          return ArchiveDetailsPage(
                            key: ValueKey(id),
                            documentId: id,
                            initial: extra is ArchiveDocument ? extra : null,
                            onEdit: (document) => openArchiveForm(
                              context,
                              args: ArchiveFormArgs(document: document),
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                  GoRoute(
                    path: AppRoutes.workReportsSegment,
                    builder: (context, state) => WorkReportsPage(
                      onOpen: (report) => context.go(
                        AppRoutes.workReportDetails(report.id),
                        extra: report,
                      ),
                      onOpenNotifications: () =>
                          context.go(AppRoutes.moreNotifications),
                    ),
                    routes: [
                      GoRoute(
                        path: ':${AppRoutes.workReportIdParam}',
                        builder: (context, state) {
                          final id = int.tryParse(
                                state.pathParameters[
                                        AppRoutes.workReportIdParam] ??
                                    '',
                              ) ??
                              0;
                          final extra = state.extra;
                          return WorkReportDetailsPage(
                            key: ValueKey(id),
                            reportId: id,
                            initial: extra is WorkReport ? extra : null,
                            onOpenProject: (projectId) => context.go(
                              AppRoutes.projectDetails(projectId),
                            ),
                            onOpenTask: (taskId) => context.go(
                              AppRoutes.taskDetails(taskId),
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                  GoRoute(
                    path: AppRoutes.auditLogsSegment,
                    builder: (context, state) => const AuditLogsPage(),
                  ),
                  GoRoute(
                    path: AppRoutes.ticketRequestsSegment,
                    builder: (context, state) => _ticketRequestsPage(
                      context,
                      state,
                      listPath: AppRoutes.moreTicketRequests,
                      detailsPath: AppRoutes.moreTicketDetails,
                      notificationsPath: AppRoutes.moreNotifications,
                    ),
                    routes: [
                      GoRoute(
                        path: ':${AppRoutes.ticketIdParam}',
                        builder: (context, state) => _ticketDetailsPage(
                          context,
                          state,
                          listPath: AppRoutes.moreTicketRequests,
                        ),
                      ),
                    ],
                  ),
                  GoRoute(
                    path: AppRoutes.rolesSegment,
                    builder: (context, state) => RolesPage(
                      onOpenRole: (role) =>
                          context.go(AppRoutes.roleDetails(role.id)),
                      onNewRole: () => openRoleForm(context),
                    ),
                    routes: [
                      GoRoute(
                        path: ':${AppRoutes.roleIdParam}',
                        builder: (context, state) {
                          final id = int.tryParse(
                                state.pathParameters[AppRoutes.roleIdParam] ??
                                    '',
                              ) ??
                              0;
                          return RoleDetailsPage(
                            key: ValueKey(id),
                            roleId: id,
                            onEdit: (role) => openRoleForm(
                              context,
                              args: RoleFormArgs(role: role),
                            ),
                            onAddChild: (parent) => openRoleForm(
                              context,
                              args: RoleFormArgs(parentId: parent.id),
                            ),
                            onOpenRole: (role) =>
                                context.go(AppRoutes.roleDetails(role.id)),
                          );
                        },
                      ),
                    ],
                  ),
                  // نفس الصفحة تحت فرع المزيد، فيعود الرجوع إلى المزيد.
                  GoRoute(
                    path: AppRoutes.teamSegment,
                    builder: (context, state) => MembersPage(
                      onOpenNotifications: () =>
                          context.go(AppRoutes.moreNotifications),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    ],
  );
}
