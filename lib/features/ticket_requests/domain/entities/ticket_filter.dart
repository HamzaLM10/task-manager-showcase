import 'package:equatable/equatable.dart';

import 'ticket_request.dart';

/// تبويبات صفحة الطلبات. "المقبولة" تضم كل ما تجاوز المراجعة بالقبول
/// (مقبول، قيد التنفيذ، مكتمل) والبطاقة تعرض حالتها الدقيقة.
enum TicketTab {
  all,
  pending,
  accepted,
  rejected;

  bool matches(TicketStatus status) {
    return switch (this) {
      TicketTab.all => true,
      TicketTab.pending => status == TicketStatus.pending,
      TicketTab.accepted => status == TicketStatus.approved ||
          status == TicketStatus.inProgress ||
          status == TicketStatus.completed,
      TicketTab.rejected => status == TicketStatus.rejected,
    };
  }

  /// يحوّل مفتاح حالة قادم من الداشبورد (قيم الـ API أو "all") إلى تبويب.
  static TicketTab fromStatusKey(String? key) {
    return switch (key) {
      'pending' => TicketTab.pending,
      'rejected' => TicketTab.rejected,
      'approved' || 'in_progress' || 'completed' => TicketTab.accepted,
      _ => TicketTab.all,
    };
  }
}

/// معامل `type` في GET /ticket-requests.
enum TicketScope {
  all('all'),
  created('created'),
  assigned('assigned');

  const TicketScope(this.apiValue);

  final String apiValue;
}

/// فلتر يُرسل للسيرفر: مصدر الطلبات وموظف محدد. [userName] للعرض فقط.
class TicketFilter extends Equatable {
  const TicketFilter({
    this.scope = TicketScope.all,
    this.userId,
    this.userName,
  });

  final TicketScope scope;
  final int? userId;
  final String? userName;

  bool get isEmpty => scope == TicketScope.all && userId == null;

  @override
  List<Object?> get props => [scope, userId, userName];
}
