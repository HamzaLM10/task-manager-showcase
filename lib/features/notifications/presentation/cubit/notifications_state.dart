part of 'notifications_cubit.dart';

sealed class NotificationsState extends Equatable {
  const NotificationsState();

  @override
  List<Object?> get props => const [];
}

final class NotificationsLoading extends NotificationsState {
  const NotificationsLoading();
}

final class NotificationsFailed extends NotificationsState {
  const NotificationsFailed(this.failure);

  final Failure failure;

  @override
  List<Object?> get props => [failure];
}

final class NotificationsLoaded extends NotificationsState {
  const NotificationsLoaded({
    required this.items,
    this.filter = NotificationFilter.all,
    this.hasMore = false,
    this.isLoadingMore = false,
    this.cachedAt,
    this.isRefreshing = false,
    this.refreshFailure,
    this.failureTick = 0,
  });

  /// كل ما حُمّل حتى الآن (الصفحات المتتالية)، بترتيب السيرفر (الأحدث أولاً).
  final List<AppNotification> items;
  final NotificationFilter filter;
  final bool hasMore;
  final bool isLoadingMore;

  /// غير null يعني أن البيانات من الكاش ولم تُحدَّث بعد.
  final DateTime? cachedAt;
  final bool isRefreshing;
  final Failure? refreshFailure;
  final int failureTick;

  List<AppNotification> get visible {
    return switch (filter) {
      NotificationFilter.all => items,
      NotificationFilter.unread => [
          for (final item in items)
            if (!item.isRead) item,
        ],
      NotificationFilter.read => [
          for (final item in items)
            if (item.isRead) item,
        ],
    };
  }

  bool get hasUnread => items.any((item) => !item.isRead);

  NotificationsLoaded copyWith({
    List<AppNotification>? items,
    NotificationFilter? filter,
    bool? hasMore,
    bool? isLoadingMore,
    bool? isRefreshing,
    Failure? refreshFailure,
    int? failureTick,
  }) {
    return NotificationsLoaded(
      items: items ?? this.items,
      filter: filter ?? this.filter,
      hasMore: hasMore ?? this.hasMore,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      cachedAt: cachedAt,
      isRefreshing: isRefreshing ?? this.isRefreshing,
      refreshFailure: refreshFailure ?? this.refreshFailure,
      failureTick: failureTick ?? this.failureTick,
    );
  }

  @override
  List<Object?> get props => [
        items,
        filter,
        hasMore,
        isLoadingMore,
        cachedAt,
        isRefreshing,
        refreshFailure,
        failureTick,
      ];
}
