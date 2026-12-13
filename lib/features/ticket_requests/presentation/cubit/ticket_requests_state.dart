part of 'ticket_requests_cubit.dart';

sealed class TicketRequestsState extends Equatable {
  const TicketRequestsState();

  @override
  List<Object?> get props => const [];
}

final class TicketRequestsLoading extends TicketRequestsState {
  const TicketRequestsLoading();
}

final class TicketRequestsFailed extends TicketRequestsState {
  const TicketRequestsFailed(this.failure);

  final Failure failure;

  @override
  List<Object?> get props => [failure];
}

final class TicketRequestsLoaded extends TicketRequestsState {
  const TicketRequestsLoaded({
    required this.items,
    this.tab = TicketTab.all,
    this.filter = const TicketFilter(),
    this.cachedAt,
    this.isRefreshing = false,
    this.refreshFailure,
    this.failureTick = 0,
    this.busyId,
  });

  /// كل الطلبات المحمّلة (تبويب "الكل")؛ التبويبات تفلتر محلياً.
  final List<TicketRequest> items;
  final TicketTab tab;
  final TicketFilter filter;

  /// غير null يعني أن البيانات من الكاش ولم تُحدَّث من السيرفر بعد.
  final DateTime? cachedAt;
  final bool isRefreshing;
  final Failure? refreshFailure;
  final int failureTick;

  /// الطلب الجاري تنفيذ قرار عليه (موافقة/رفض/إسناد).
  final int? busyId;

  List<TicketRequest> get visible => [
        for (final item in items)
          if (tab.matches(item.status)) item,
      ];

  TicketRequestsLoaded copyWith({
    List<TicketRequest>? items,
    TicketTab? tab,
    TicketFilter? filter,
    bool? isRefreshing,
    Failure? refreshFailure,
    int? failureTick,
    int? busyId,
    bool clearBusy = false,
  }) {
    return TicketRequestsLoaded(
      items: items ?? this.items,
      tab: tab ?? this.tab,
      filter: filter ?? this.filter,
      cachedAt: cachedAt,
      isRefreshing: isRefreshing ?? this.isRefreshing,
      refreshFailure: refreshFailure ?? this.refreshFailure,
      failureTick: failureTick ?? this.failureTick,
      busyId: clearBusy ? null : (busyId ?? this.busyId),
    );
  }

  @override
  List<Object?> get props => [
        items,
        tab,
        filter,
        cachedAt,
        isRefreshing,
        refreshFailure,
        failureTick,
        busyId,
      ];
}
