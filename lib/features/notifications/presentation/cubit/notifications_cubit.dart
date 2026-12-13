import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/events/data_change_bus.dart';
import '../../../../core/notifications/unread_badge_cubit.dart';
import '../../domain/entities/app_notification.dart';
import '../../domain/usecases/notifications_use_cases.dart';

part 'notifications_state.dart';

class NotificationsCubit extends Cubit<NotificationsState> {
  NotificationsCubit({
    required GetCachedNotificationsUseCase getCached,
    required GetNotificationsPageUseCase getPage,
    required MarkNotificationReadUseCase markRead,
    required MarkAllNotificationsReadUseCase markAllRead,
    required GetNotificationsUnreadCountUseCase getUnreadCount,
    required UnreadBadgeCubit badge,
    required DataChangeBus changes,
  })  : _getCached = getCached,
        _getPage = getPage,
        _markRead = markRead,
        _markAllRead = markAllRead,
        _getUnreadCount = getUnreadCount,
        _badge = badge,
        super(const NotificationsLoading()) {
    // وصل إشعار جديد والصفحة مفتوحة: نحدّث القائمة بصمت.
    _changesSubscription = changes.stream.listen((change) {
      if (change == DataChange.notifications && state is NotificationsLoaded) {
        unawaited(refresh());
      }
    });
  }

  StreamSubscription<DataChange>? _changesSubscription;

  final GetCachedNotificationsUseCase _getCached;
  final GetNotificationsPageUseCase _getPage;
  final MarkNotificationReadUseCase _markRead;
  final MarkAllNotificationsReadUseCase _markAllRead;
  final GetNotificationsUnreadCountUseCase _getUnreadCount;
  final UnreadBadgeCubit _badge;

  int _page = 1;
  int _requestId = 0;

  /// تحميل أولي أو إعادة محاولة: الكاش أولاً إن وُجد ثم السيرفر.
  Future<void> load() async {
    final cached = await _getCached();
    if (isClosed) {
      return;
    }
    if (cached == null) {
      emit(const NotificationsLoading());
    } else {
      emit(
        NotificationsLoaded(
          items: cached.items,
          filter: _currentFilter,
          cachedAt: cached.cachedAt,
          isRefreshing: true,
        ),
      );
    }
    await _fetchFirstPage();
  }

  /// سحب للتحديث أو وصول إشعار جديد: يُبقي القائمة الحالية ظاهرة.
  Future<void> refresh() async {
    final current = state;
    if (current is NotificationsLoaded) {
      emit(current.copyWith(isRefreshing: true));
    }
    await _fetchFirstPage();
  }

  NotificationFilter get _currentFilter {
    final current = state;
    return current is NotificationsLoaded
        ? current.filter
        : NotificationFilter.all;
  }

  Future<void> _fetchFirstPage() async {
    final requestId = ++_requestId;
    final previous = state is NotificationsLoaded
        ? state as NotificationsLoaded
        : null;

    // قائمة الصفحة الأولى وعدّاد غير المقروء بالتوازي (العدّاد بأفضل جهد).
    final (page, unread) = await (_getPage(1), _getUnreadCount()).wait;
    if (isClosed || requestId != _requestId) {
      return;
    }

    unread.fold((_) {}, _badge.set);

    page.fold(
      (failure) {
        if (previous == null) {
          emit(NotificationsFailed(failure));
        } else {
          emit(
            previous.copyWith(
              isRefreshing: false,
              refreshFailure: failure,
              failureTick: previous.failureTick + 1,
            ),
          );
        }
      },
      (data) {
        _page = 1;
        emit(
          NotificationsLoaded(
            items: data.items,
            filter: previous?.filter ?? NotificationFilter.all,
            hasMore: data.hasNext,
            failureTick: previous?.failureTick ?? 0,
          ),
        );
      },
    );
  }

  /// الصفحة التالية عند وصول المستخدم لنهاية القائمة.
  Future<void> loadMore() async {
    final current = state;
    if (current is! NotificationsLoaded ||
        !current.hasMore ||
        current.isLoadingMore ||
        current.isRefreshing) {
      return;
    }
    emit(current.copyWith(isLoadingMore: true));
    final next = _page + 1;
    final result = await _getPage(next);
    if (isClosed) {
      return;
    }
    final latest = state;
    if (latest is! NotificationsLoaded) {
      return;
    }
    result.fold(
      (failure) => emit(
        latest.copyWith(
          isLoadingMore: false,
          refreshFailure: failure,
          failureTick: latest.failureTick + 1,
        ),
      ),
      (data) {
        _page = next;
        final known = latest.items.map((item) => item.id).toSet();
        emit(
          latest.copyWith(
            items: [
              ...latest.items,
              for (final item in data.items)
                if (!known.contains(item.id)) item,
            ],
            hasMore: data.hasNext,
            isLoadingMore: false,
          ),
        );
      },
    );
  }

  void setFilter(NotificationFilter filter) {
    final current = state;
    if (current is NotificationsLoaded && current.filter != filter) {
      emit(current.copyWith(filter: filter));
    }
  }

  /// تعليم فوري (optimistic) ثم السيرفر. عند الفشل يُعاد الإشعار غير مقروء
  /// ويصل الخطأ للواجهة عبر failureTick.
  Future<void> markRead(String id) async {
    final current = state;
    if (current is! NotificationsLoaded) {
      return;
    }
    final index = current.items.indexWhere((item) => item.id == id);
    if (index < 0 || current.items[index].isRead) {
      return;
    }
    final original = current.items[index];
    _replace(index, original.markedRead(DateTime.now()));
    _badge.decrement();

    final result = await _markRead(id);
    if (isClosed) {
      return;
    }
    result.fold(
      (failure) {
        final latest = state;
        if (latest is! NotificationsLoaded) {
          return;
        }
        final again = latest.items.indexWhere((item) => item.id == id);
        if (again >= 0) {
          _replace(again, original.markedUnread());
        }
        _badge.set(_badge.state + 1);
        final after = state;
        if (after is NotificationsLoaded) {
          emit(
            after.copyWith(
              refreshFailure: failure,
              failureTick: after.failureTick + 1,
            ),
          );
        }
      },
      (_) {},
    );
  }

  /// يعلّم كل الإشعارات كمقروءة. يعيد null عند النجاح وإلا الفشل.
  Future<Failure?> markAllRead() async {
    final current = state;
    if (current is! NotificationsLoaded || !current.hasUnread) {
      return null;
    }
    final before = current.items;
    final badgeBefore = _badge.state;
    final now = DateTime.now();
    emit(
      current.copyWith(
        items: [for (final item in before) item.markedRead(now)],
      ),
    );
    _badge.reset();

    final result = await _markAllRead();
    if (isClosed) {
      return null;
    }
    return result.fold<Failure?>(
      (failure) {
        final latest = state;
        if (latest is NotificationsLoaded) {
          emit(latest.copyWith(items: before));
        }
        _badge.set(badgeBefore);
        return failure;
      },
      (_) => null,
    );
  }

  void _replace(int index, AppNotification replacement) {
    final current = state;
    if (current is! NotificationsLoaded) {
      return;
    }
    final items = [...current.items];
    items[index] = replacement;
    emit(current.copyWith(items: items));
  }

  @override
  Future<void> close() async {
    await _changesSubscription?.cancel();
    return super.close();
  }
}
