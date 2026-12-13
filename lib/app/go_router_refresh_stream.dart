import 'dart:async';

import 'package:flutter/foundation.dart';

/// يحوّل Stream (حالات AuthBloc) إلى Listenable ليعيد go_router تقييم
/// الـ redirect عند كل تغيّر في حالة الجلسة.
class GoRouterRefreshStream extends ChangeNotifier {
  GoRouterRefreshStream(Stream<dynamic> stream) {
    _subscription = stream.listen((_) => notifyListeners());
  }

  late final StreamSubscription<dynamic> _subscription;

  @override
  void dispose() {
    _subscription.cancel();
    super.dispose();
  }
}
