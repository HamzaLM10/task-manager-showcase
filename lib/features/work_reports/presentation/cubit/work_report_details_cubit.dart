import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/work_report.dart';
import '../../domain/usecases/work_reports_use_cases.dart';
import 'work_report_details_state.dart';

/// تفاصيل تقرير. إن وصلتنا نسخة من القائمة نعرضها فوراً ثم نحدّثها من
/// السيرفر (القائمة تعيد الحقول نفسها، فالتحديث للتأكد فقط).
class WorkReportDetailsCubit extends Cubit<WorkReportDetailsState> {
  WorkReportDetailsCubit({
    required this.reportId,
    required WorkReport? initial,
    required GetWorkReportUseCase getReport,
  })  : _getReport = getReport,
        super(
          initial == null
              ? const WorkReportDetailsLoading()
              : WorkReportDetailsLoaded(report: initial, isRefreshing: true),
        );

  final int reportId;
  final GetWorkReportUseCase _getReport;

  /// تحميل أولي، أو إعادة محاولة بعد فشل، أو سحب للتحديث.
  Future<void> load() async {
    final before = state;
    if (before is WorkReportDetailsFailed) {
      emit(const WorkReportDetailsLoading());
    } else if (before is WorkReportDetailsLoaded) {
      emit(
        WorkReportDetailsLoaded(
          report: before.report,
          isRefreshing: true,
          failureTick: before.failureTick,
        ),
      );
    }

    final result = await _getReport(reportId);
    if (isClosed) {
      return;
    }

    result.fold(
      (failure) {
        final current = state;
        if (current is WorkReportDetailsLoaded) {
          emit(
            WorkReportDetailsLoaded(
              report: current.report,
              refreshFailure: failure,
              failureTick: current.failureTick + 1,
            ),
          );
        } else {
          emit(WorkReportDetailsFailed(failure));
        }
      },
      (report) {
        final current = state;
        emit(
          WorkReportDetailsLoaded(
            report: report,
            failureTick:
                current is WorkReportDetailsLoaded ? current.failureTick : 0,
          ),
        );
      },
    );
  }
}
