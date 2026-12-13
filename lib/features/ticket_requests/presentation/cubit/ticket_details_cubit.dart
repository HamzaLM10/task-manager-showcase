import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/error/result.dart';
import '../../../../core/events/data_change_bus.dart';
import '../../domain/entities/ticket_request.dart';
import '../../domain/usecases/ticket_requests_use_cases.dart';

class TicketDetailsState extends Equatable {
  const TicketDetailsState({
    this.ticket,
    this.failure,
    this.isRefreshing = false,
    this.isActing = false,
  });

  /// null قبل وصول أول استجابة (إن لم تُمرَّر نسخة أولية من القائمة).
  final TicketRequest? ticket;

  /// فشل التحميل حين لا توجد نسخة نعرضها.
  final Failure? failure;
  final bool isRefreshing;

  /// قرار (موافقة/رفض/إسناد) قيد التنفيذ.
  final bool isActing;

  TicketDetailsState copyWith({
    TicketRequest? ticket,
    Failure? failure,
    bool clearFailure = false,
    bool? isRefreshing,
    bool? isActing,
  }) {
    return TicketDetailsState(
      ticket: ticket ?? this.ticket,
      failure: clearFailure ? null : (failure ?? this.failure),
      isRefreshing: isRefreshing ?? this.isRefreshing,
      isActing: isActing ?? this.isActing,
    );
  }

  @override
  List<Object?> get props => [ticket, failure, isRefreshing, isActing];
}

/// تفاصيل طلب واحد. تبدأ من نسخة القائمة [initial] إن وُجدت (تظهر فوراً) ثم
/// تحدّث من السيرفر. لا كاش محلي لها.
class TicketDetailsCubit extends Cubit<TicketDetailsState> {
  TicketDetailsCubit({
    required int ticketId,
    TicketRequest? initial,
    required GetTicketRequestUseCase getTicket,
    required ReviewTicketRequestUseCase review,
    required AssignTicketRequestUseCase assign,
    required DataChangeBus changes,
  })  : _ticketId = ticketId,
        _getTicket = getTicket,
        _review = review,
        _assign = assign,
        super(TicketDetailsState(ticket: initial, isRefreshing: true)) {
    _changesSubscription = changes.stream.listen((change) {
      if (change == DataChange.ticketRequests) {
        unawaited(load());
      }
    });
  }

  StreamSubscription<DataChange>? _changesSubscription;

  final int _ticketId;
  final GetTicketRequestUseCase _getTicket;
  final ReviewTicketRequestUseCase _review;
  final AssignTicketRequestUseCase _assign;

  Future<void> load() async {
    emit(state.copyWith(isRefreshing: true, clearFailure: true));
    final result = await _getTicket(_ticketId);
    if (isClosed) {
      return;
    }
    result.fold(
      (failure) {
        // إن كانت عندنا نسخة نبقيها ونتجاهل فشل التحديث.
        emit(
          state.ticket == null
              ? state.copyWith(isRefreshing: false, failure: failure)
              : state.copyWith(isRefreshing: false),
        );
      },
      (ticket) => emit(state.copyWith(ticket: ticket, isRefreshing: false)),
    );
  }

  Future<Result<TicketRequest>> review(
    TicketRequest ticket, {
    required bool approve,
    String? rejectionReason,
  }) {
    return _act(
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
      () => _assign(ticket: ticket, assigneeIds: assigneeIds, note: note),
    );
  }

  Future<Result<TicketRequest>> _act(
    Future<Result<TicketRequest>> Function() action,
  ) async {
    emit(state.copyWith(isActing: true));
    final result = await action();
    if (isClosed) {
      return result;
    }
    emit(
      result is Success<TicketRequest>
          ? state.copyWith(ticket: result.data, isActing: false)
          : state.copyWith(isActing: false),
    );
    return result;
  }

  @override
  Future<void> close() {
    _changesSubscription?.cancel();
    return super.close();
  }
}
