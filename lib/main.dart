import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import 'app/app_router.dart';
import 'core/config/app_config.dart'; 
import 'core/database/app_database.dart';
import 'core/di/injection.dart';
import 'core/events/data_change_bus.dart';
import 'core/localization/locale_cubit.dart';
import 'core/notifications/push_service.dart';
import 'core/notifications/unread_badge_cubit.dart';
import 'core/theme/app_theme.dart';
import 'core/theme/theme_cubit.dart';
import 'features/auth/auth_injection.dart';
import 'features/auth/presentation/bloc/auth_bloc.dart';
import 'features/comments/comments_injection.dart';
import 'features/dashboard/dashboard_injection.dart';
import 'features/members/members_injection.dart';
import 'features/notifications/notifications_injection.dart';
import 'features/notifications/notifications_sync.dart';
import 'features/projects/projects_injection.dart';
import 'features/announcements/announcements_injection.dart';
import 'features/archive/archive_injection.dart';
import 'features/ticket_requests/ticket_requests_injection.dart';
import 'features/roles/roles_injection.dart';
import 'features/shared_documents/shared_documents_injection.dart';
import 'features/work_reports/work_reports_injection.dart';
import 'features/audit_logs/audit_logs_injection.dart';
import 'features/tasks/tasks_injection.dart';
import 'l10n/app_localizations.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await configureDependencies(AppConfig.staging);
  registerAuthDependencies(getIt);
  registerDashboardDependencies(getIt);
  registerMembersDependencies(getIt);
  registerRolesDependencies(getIt);
  registerAnnouncementsDependencies(getIt);
  registerSharedDocumentsDependencies(getIt);
  registerArchiveDependencies(getIt);
  registerWorkReportsDependencies(getIt);
  registerAuditLogsDependencies(getIt);
  registerTicketRequestsDependencies(getIt);
  registerProjectsDependencies(getIt);
  registerCommentsDependencies(getIt);
  registerTasksDependencies(getIt);
  registerNotificationsDependencies(getIt);
  // تهيئة Firebase (تفشل بصمت إن لم يُضبط بعد فيعمل التطبيق بلا push).
  await getIt<PushService>().init();
  _clearCacheOnSignOut();
  getIt<NotificationsSync>().start();
  getIt<AuthBloc>().add(const AuthStarted());
  runApp(const TaskApp());
}

/// يمسح الكاش المحلي عند أي AuthUnauthenticated (خروج أو انتهاء جلسة أو فشل
/// استعادة حقيقي). الاشتراك يعيش مع التطبيق كله، لذلك لا يُلغى.
void _clearCacheOnSignOut() {
  getIt<AuthBloc>().stream.listen((state) {
    if (state is AuthUnauthenticated) {
      unawaited(getIt<AppDatabase>().clearAll());
    }
  });
}

class TaskApp extends StatefulWidget {
  const TaskApp({super.key});

  @override
  State<TaskApp> createState() => _TaskAppState();
}

class _TaskAppState extends State<TaskApp> with WidgetsBindingObserver {
  // الـ router يُنشأ مرة واحدة، وإلا ضاع موضع التنقل مع كل rebuild.
  late final GoRouter _router = createAppRouter(getIt<AuthBloc>());

  // لعرض شريط الإشعار الذي يصل والتطبيق مفتوح (فوق أي صفحة).
  final GlobalKey<ScaffoldMessengerState> _messengerKey =
      GlobalKey<ScaffoldMessengerState>();

  StreamSubscription<PushMessage>? _foregroundPushSub;
  StreamSubscription<PushMessage>? _openedPushSub;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);

    final push = getIt<PushService>();
    _foregroundPushSub = push.foreground.listen(_onForegroundPush);
    _openedPushSub = push.opened.listen((_) => _openNotifications());
    // إشعار ضُغط والتطبيق مغلق تماماً: نفتح صفحة الإشعارات بعد أول إطار.
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final initial = await push.takeInitialMessage();
      if (initial != null && mounted) {
        _openNotifications();
      }
    });
  }

  void _openNotifications() {
    // غير المسجل يُعاد توجيهه إلى /auth تلقائياً.
    _router.go(AppRoutes.homeNotifications);
  }

  /// إشعار وصل والتطبيق مفتوح: النظام لا يعرضه، فنحدّث العدّاد والقائمة
  /// ونعرض شريطاً صغيراً يفتح صفحة الإشعارات عند الضغط.
  void _onForegroundPush(PushMessage message) {
    unawaited(getIt<NotificationsSync>().refreshUnread());
    getIt<DataChangeBus>().notify(DataChange.notifications);

    final title = message.title;
    final body = message.body;
    if (title == null && body == null) {
      return;
    }
    _messengerKey.currentState
      ?..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          duration: const Duration(seconds: 5),
          content: InkWell(
            onTap: () {
              _messengerKey.currentState?.hideCurrentSnackBar();
              _openNotifications();
            },
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (title != null)
                  Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                if (body != null)
                  Text(body, maxLines: 2, overflow: TextOverflow.ellipsis),
              ],
            ),
          ),
        ),
      );
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      getIt<AuthBloc>().add(const AuthTenantRefreshRequested());
      unawaited(getIt<NotificationsSync>().refreshUnread());
    }
  }

  @override
  void dispose() {
    unawaited(_foregroundPushSub?.cancel());
    unawaited(_openedPushSub?.cancel());
    WidgetsBinding.instance.removeObserver(this);
    _router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<ThemeCubit>.value(value: getIt<ThemeCubit>()),
        BlocProvider<LocaleCubit>.value(value: getIt<LocaleCubit>()),
        BlocProvider<AuthBloc>.value(value: getIt<AuthBloc>()),
        BlocProvider<UnreadBadgeCubit>.value(value: getIt<UnreadBadgeCubit>()),
      ],
      // اللغة والثيم يُقرآن معاً: أي تغيير في أحدهما يعيد بناء MaterialApp
      // فقط (الـ router نفسه لا يُعاد إنشاؤه، فلا يضيع موضع التنقل).
      child: Builder(
        builder: (context) {
          final themeMode = context.watch<ThemeCubit>().state;
          final locale = context.watch<LocaleCubit>().state;
          return MaterialApp.router(
            title: 'Task Manager',
            debugShowCheckedModeBanner: false,
            theme: AppTheme.light,
            darkTheme: AppTheme.dark,
            themeMode: themeMode,
            // null = لغة الجهاز (يختار Flutter من supportedLocales).
            locale: locale,
            routerConfig: _router,
            scaffoldMessengerKey: _messengerKey,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
          );
        },
      ),
    );
  }
}
