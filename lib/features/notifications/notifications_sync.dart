import 'dart:async';

import '../../core/notifications/push_service.dart';
import '../../core/notifications/unread_badge_cubit.dart';
import '../auth/presentation/bloc/auth_bloc.dart';
import 'domain/usecases/notifications_use_cases.dart';

/// يربط الإشعارات بحياة التطبيق (يُنشأ ويُبدأ مرة واحدة من main.dart):
/// - بعد تسجيل الدخول أو استعادة الجلسة: يحدّث عدّاد الجرس ويفعّل push.
/// - عند الخروج: يصفّر العدّاد ويلغي push للجهاز.
/// - عند عودة التطبيق للواجهة أو وصول إشعار: يحدّث العدّاد.
class NotificationsSync {
  NotificationsSync({
    required AuthBloc auth,
    required UnreadBadgeCubit badge,
    required GetNotificationsUnreadCountUseCase getUnreadCount,
    required PushService push,
  })  : _auth = auth,
        _badge = badge,
        _getUnreadCount = getUnreadCount,
        _push = push;

  final AuthBloc _auth;
  final UnreadBadgeCubit _badge;
  final GetNotificationsUnreadCountUseCase _getUnreadCount;
  final PushService _push;

  StreamSubscription<AuthState>? _authSub;
  bool _wasAuthenticated = false;

  void start() {
    _authSub ??= _auth.stream.listen(_onAuth);
    _onAuth(_auth.state);
  }

  void _onAuth(AuthState state) {
    final authenticated = state is AuthAuthenticated;
    if (authenticated == _wasAuthenticated) {
      return;
    }
    _wasAuthenticated = authenticated;
    if (authenticated) {
      unawaited(refreshUnread());
      unawaited(_push.enableForUser());
    } else {
      _badge.reset();
      unawaited(_push.disableForUser());
    }
  }

  /// يحدّث عدّاد الجرس من السيرفر. فشله يُتجاهل (يبقى العدّاد السابق).
  Future<void> refreshUnread() async {
    if (_auth.state is! AuthAuthenticated) {
      return;
    }
    final result = await _getUnreadCount();
    result.fold((_) {}, _badge.set);
  }

  Future<void> dispose() async {
    await _authSub?.cancel();
    _authSub = null;
  }
}
