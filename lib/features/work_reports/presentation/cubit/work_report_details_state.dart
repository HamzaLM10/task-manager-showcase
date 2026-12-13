import 'package:equatable/equatable.dart';

import '../../../../core/error/failures.dart';
import '../../domain/entities/work_report.dart';

sealed class WorkReportDetailsState extends Equatable {
  const WorkReportDetailsState();

  @override
  List<Object?> get props => const [];
}

/// لا نسخة من التقرير بعد (فتح مباشر بلا بيانات من القائمة).
final class WorkReportDetailsLoading extends WorkReportDetailsState {
  const WorkReportDetailsLoading();
}

final class WorkReportDetailsFailed extends WorkReportDetailsState {
  const WorkReportDetailsFailed(this.failure);

  final Failure failure;

  @override
  List<Object?> get props => [failure];
}

final class WorkReportDetailsLoaded extends WorkReportDetailsState {
  const WorkReportDetailsLoaded({
    required this.report,
    this.isRefreshing = false,
    this.refreshFailure,
    this.failureTick = 0,
  });

  final WorkReport report;
  final bool isRefreshing;

  /// فشل تحديث مع بقاء البيانات القديمة. [failureTick] يزداد مع كل فشل
  /// حتى يصل للـ listener حتى لو تكرر نفس الخطأ.
  final Failure? refreshFailure;
  final int failureTick;

  @override
  List<Object?> get props => [
        report,
        isRefreshing,
        refreshFailure,
        failureTick,
      ];
}
