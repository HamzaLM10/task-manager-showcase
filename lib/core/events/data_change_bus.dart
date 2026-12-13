import 'dart:async';

/// أنواع البيانات التي قد تتغير من شاشة وتهمّ شاشات أخرى.
enum DataChange { projects, tasks, notifications, roles, announcements, ticketRequests, sharedDocuments, archive }

/// ناقل أحداث بسيط: عند نجاح إنشاء/تعديل/حذف مشروع أو مهمة يُعلن الـ
/// repository أن البيانات تغيّرت، فتحدّث القوائم والرئيسية نفسها دون أن
/// تعرف إحداها الأخرى.
class DataChangeBus {
  final StreamController<DataChange> _controller =
      StreamController<DataChange>.broadcast();

  Stream<DataChange> get stream => _controller.stream;

  void notify(DataChange change) {
    if (!_controller.isClosed) {
      _controller.add(change);
    }
  }

  Future<void> dispose() => _controller.close();
}
