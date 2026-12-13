import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/error/result.dart';
import '../../../../core/events/data_change_bus.dart';
import '../../domain/entities/ticket_filter.dart';
import '../../domain/entities/ticket_request.dart';
import '../../domain/usecases/ticket_requests_use_cases.dart';

part 'ticket_requests_state.dart';

/// قائمة طلبات الموظفين: الكاش أولاً ثم السيرفر، البحث والفلتر (الموظف
/// ومصدر الطلب) من السيرفر، والتبويبات محلية على ما حُمّل. قرارات المدير
/// (موافقة/رفض/إسناد) تحدّث العنصر فوراً ثم تعلن التغيير عبر الـ bus.
class TicketRequestsCubit extends Cubit<TicketRequestsState> {
  TicketRequestsCubit({
    required GetCachedTicketRequestsUseCase getCached,
    required GetTicketRequestsUseCase getTickets,
    required ReviewTicketRequestUseCase review,
    required AssignTicketRequestUseCase assign,
    required DataChangeBus changes,
  })  : _getCached = getCached,
        _getTickets = getTickets,
        _review = review,
        _assign = assign,
        super(const TicketRequestsLoading()) {
    // تغيّرت الطلبات (من التفاصيل مثلاً): نحدّث القائمة بصمت.
    _changesSubscription = changes.stream.listen((change) {
      if (change == DataChange.ticketRequests &&
          state is TicketRequestsLoaded) {
        unawaited(fetch());
      }
    });
  }

  StreamSubscription<DataChange>? _changesSubscription;

  final GetCachedTicketRequestsUseCase _getCached;
  final GetTicketRequestsUseCase _getTickets;
  final ReviewTicketRequestUseCase _review;
  final AssignTicketRequestUseCase _assign;

  TicketTab _tab = TicketTab.all;
  String _query = '';
  TicketFilter _filter = const TicketFilter();
  int _requestId = 0;

  TicketTab get tab => _tab;
  TicketFilter get filter => _filter;

  /// تحميل أولي أو إعادة محاولة. الكاش للقائمة الكاملة فقط.
  Future<void> load() async {
    if (_query.isEmpty && _filter.isEmpty) {
      final cached = await _getCached();
      if (isClosed) {
        return;
      }
      if (cached != null) {
        emit(
          TicketRequestsLoaded(
            items: cached.items,
            tab: _tab,
            filter: _filter,
            cachedAt: cached.cachedAt,
            isRefreshing: true,
          ),
        );
      } else {
        emit(const TicketRequestsLoading());
      }
    } else {
      emit(const TicketRequestsLoading());
    }
    await fetch();
  }

  /// سحب للتحديث.
  Future<void> refresh() => fetch();

  Future<void> fetch() async {
    // رقم الطلب يمنع استجابة قديمة من الكتابة فوق أحدث (الكتابة السريعة
    // في البحث أو تبديل الفلتر).
    final requestId = ++_requestId;

    final before = state;
    if (before is TicketRequestsLoaded) {
      emit(before.copyWith(isRefreshing: true, filter: _filter));
    } else if (before is TicketRequestsFailed) {
      emit(const TicketRequestsLoading());
    }

    final result = await _getTickets(
      search: _query.isEmpty ? null : _query,
      filter: _filter,
    );
    if (isClosed || requestId != _requestId) {
      return;
    }

    result.fold(
      (failure) {
        final current = state;
        if (current is TicketRequestsLoaded) {
          emit(
            current.copyWith(
              isRefreshing: false,
              refreshFailure: failure,
              failureTick: current.failureTick + 1,
            ),
          );
        } else {
          emit(TicketRequestsFailed(failure));
        }
      },
      (items) {
        final current = state;
        emit(
          TicketRequestsLoaded(
            items: items,
            tab: _tab,
            filter: _filter,
            failureTick:
                current is TicketRequestsLoaded ? current.failureTick : 0,
            busyId: current is TicketRequestsLoaded ? current.busyId : null,
          ),
        );
      },
    );
  }

  void setTab(TicketTab tab) {
    _tab = tab;
    final current = state;
    if (current is TicketRequestsLoaded && current.tab != tab) {
      emit(current.copyWith(tab: tab));
    }
  }

  Future<void> setQuery(String query) {
    final next = query.trim();
    if (next == _query) {
      return Future<void>.value();
    }
    _query = next;
    return fetch();
  }

  Future<void> setFilter(TicketFilter filter) {
    if (filter == _filter) {
      return Future<void>.value();
    }
    _filter = filter;
    return fetch();
  }

  Future<Result<TicketRequest>> review(
    TicketRequest ticket, {
    required bool approve,
    String? rejectionReason,
  }) {
    return _act(
      ticket,
      () => _review(
        ticket: ticket,
        approve: approve,
        rejectionReason: rejectionReason,
      ),
    );
  }

  Future<Result<TicketRequest>> assign(
    TicketRequest ticket, {
    required List<int> assigneeIds,
    String? note,
  }) {
    return _act(
      ticket,
      () => _assign(ticket: ticket, assigneeIds: assigneeIds, note: note),
    );
  }

  Future<Result<TicketRequest>> _act(
    TicketRequest ticket,
    Future<Result<TicketRequest>> Function() action,
  ) async {
    final before = state;
    if (before is TicketRequestsLoaded) {
      emit(before.copyWith(busyId: ticket.id));
    }
    final result = await action();
    if (isClosed) {
      return result;
    }
    final current = state;
    if (current is TicketRequestsLoaded) {
      final updated = result is Success<TicketRequest> ? result.data : null;
      emit(
        current.copyWith(
          items: updated == null
              ? null
              : [
                  for (final item in current.items)
                    if (item.id == updated.id) updated else item,
                ],
          clearBusy: true,
        ),
      );
    }
    return result;
  }

  @override
  Future<void> close() {
    _changesSubscription?.cancel();
    return super.close();
  }
}
