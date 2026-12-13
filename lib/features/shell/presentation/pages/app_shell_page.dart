import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../widgets/app_bottom_bar.dart';
import '../widgets/quick_add_sheet.dart';

/// هيكل التطبيق بعد الدخول: محتوى التبويب الحالي + الشريط السفلي.
///
/// سلوك زر الرجوع (Android):
/// 1. صفحة فرعية مفتوحة داخل تبويب (تفاصيل مشروع، الأعضاء...): go_router يسأل
///    navigator التبويب أولاً فيغلقها، ولا يصل الحدث إلى هنا.
/// 2. جذر تبويب غير الرئيسية: canPop = false فيُستدعى onPopInvokedWithResult
///    ونعود إلى تبويب الرئيسية بدل الخروج.
/// 3. جذر الرئيسية: canPop = true فيخرج التطبيق.
class AppShellPage extends StatelessWidget {
  const AppShellPage({
    super.key,
    required this.navigationShell,
    required this.onNewProject,
    required this.onNewTask,
  });

  final StatefulNavigationShell navigationShell;

  /// يفتح نموذج مشروع جديد (التنقل من الـ router).
  final VoidCallback onNewProject;

  /// يفتح نموذج مهمة مستقلة جديدة (التنقل من الـ router).
  final VoidCallback onNewTask;

  @override
  Widget build(BuildContext context) {
    // زر الإضافة يختفي إذا كانت الشركة لا تسمح بالكتابة (allows_writes).
    final allowsWrites = context.select<AuthBloc, bool>((bloc) {
      final state = bloc.state;
      return state is AuthAuthenticated && state.session.tenant.allowsWrites;
    });

    final atHome = navigationShell.currentIndex == AppTab.home.index;

    return PopScope(
      canPop: atHome,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop || atHome) {
          return;
        }
        navigationShell.goBranch(AppTab.home.index);
      },
      child: Scaffold(
        body: navigationShell,
        bottomNavigationBar: AppBottomBar(
          currentIndex: navigationShell.currentIndex,
          showAdd: allowsWrites,
          onAdd: () {
            final auth = context.read<AuthBloc>().state;
            final canCreateProject = auth is AuthAuthenticated &&
                auth.session.tenant.allowsWrites &&
                auth.session.tenant.hasFeature('projects');
            final canCreateTask = auth is AuthAuthenticated &&
                auth.session.tenant.allowsWrites &&
                auth.session.tenant.hasFeature('tasks');
            showQuickAddSheet(
              context,
              onNewProject: onNewProject,
              canCreateProject: canCreateProject,
              onNewTask: onNewTask,
              canCreateTask: canCreateTask,
            );
          },
          onSelected: (index) {
            navigationShell.goBranch(
              index,
              // الضغط على التبويب الحالي يعيده لجذره.
              initialLocation: index == navigationShell.currentIndex,
            );
          },
        ),
      ),
    );
  }
}
