import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/error/failures.dart';
import '../../domain/entities/audit_log.dart';
import '../../domain/usecases/audit_logs_use_cases.dart';

sealed class AuditLogsState extends Equatable {
  const AuditLogsState();

  @override
  List<Object?> get props => const [];
}

final class AuditLogsLoading extends AuditLogsState {
  const AuditLogsLoading();
}

final class AuditLogsFailed extends AuditLogsState {
  const AuditLogsFailed(this.failure);

  final Failure failure;

  @override
  List<Object?> get props => [failure];
}

final class AuditLogsLoaded extends AuditLogsState {
  const AuditLogsLoaded({
    required this.logs,
    required this.hasMore,
    this.page = 1,
    this.isLoadingMore = false,
    this.isRefreshing = false,
    this.refreshFailure,
    this.failureTick = 0,
  });

  final List<AuditLog> logs;
  final bool hasMore;
  final int page;
  final bool isLoadingMore;
  final bool isRefreshing;

  /// فشل تحديث أو تحميل صفحة تالية مع بقاء البيانات الحالية.
  final Failure? refreshFailure;
  final int failureTick;

  AuditLogsLoaded copyWith({
    List<AuditLog>? logs,
    bool? hasMore,
    int? page,
    bool? isLoadingMore,
    bool? isRefreshing,
    Failure? refreshFailure,
    int? failureTick,
  }) {
    return AuditLogsLoaded(
      logs: logs ?? this.logs,
      hasMore: hasMore ?? this.hasMore,
      page: page ?? this.page,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      isRefreshing: isRefreshing ?? this.isRefreshing,
      refreshFailure: refreshFailure ?? this.refreshFailure,
      failureTick: failureTick ?? this.failureTick,
    );
  }

  @override
  List<Object?> get props => [
        logs,
        hasMore,
        page,
        isLoadingMore,
        isRefreshing,
        refreshFailure,
        failureTick,
      ];
}

class AuditLogsCubit extends Cubit<AuditLogsState> {
  AuditLogsCubit(this._getLogs) : super(const AuditLogsLoading());

  final GetAuditLogsUseCase _getLogs;

  AuditLogFilter _filter = const AuditLogFilter();
  int _requestId = 0;

  AuditLogFilter get filter => _filter;

  Future<void> load() async {
    final requestId = ++_requestId;
    emit(const AuditLogsLoading());
    final result = await _getLogs(page: 1, filter: _filter);
    if (isClosed || requestId != _requestId) {
      return;
    }
    result.fold(
      (failure) => emit(AuditLogsFailed(failure)),
      (data) => emit(AuditLogsLoaded(logs: data.logs, hasMore: data.hasMore)),
    );
  }

  /// سحب للتحديث: تبقى البيانات القديمة ظاهرة إن فشل الطلب.
  Future<void> refresh() async {
    final current = state;
    if (current is! AuditLogsLoaded) {
      return load();
    }
    final requestId = ++_requestId;
    emit(current.copyWith(isRefreshing: true, isLoadingMore: false));
    final result = await _getLogs(page: 1, filter: _filter);
    if (isClosed || requestId != _requestId) {
      return;
    }
    result.fold(
      (failure) => emit(
        current.copyWith(
          isRefreshing: false,
          isLoadingMore: false,
          refreshFailure: failure,
          failureTick: current.failureTick + 1,
        ),
      ),
      (data) => emit(AuditLogsLoaded(logs: data.logs, hasMore: data.hasMore)),
    );
  }

  Future<void> applyFilter(AuditLogFilter next) async {
    if (next == _filter) {
      return;
    }
    _filter = next;
    await load();
  }

  /// الصفحة التالية عند الاقتراب من نهاية القائمة.
  Future<void> loadMore() async {
    final current = state;
    if (current is! AuditLogsLoaded ||
        !current.hasMore ||
        current.isLoadingMore ||
        current.isRefreshing) {
      return;
    }
    final requestId = ++_requestId;
    emit(current.copyWith(isLoadingMore: true));
    final result = await _getLogs(page: current.page + 1, filter: _filter);
    if (isClosed || requestId != _requestId) {
      return;
    }
    result.fold(
      (failure) => emit(
        current.copyWith(
          isLoadingMore: false,
          refreshFailure: failure,
          failureTick: current.failureTick + 1,
        ),
      ),
      (data) => emit(
        AuditLogsLoaded(
          logs: [...current.logs, ...data.logs],
          hasMore: data.hasMore,
          page: current.page + 1,
          failureTick: current.failureTick,
        ),
      ),
    );
  }
}
