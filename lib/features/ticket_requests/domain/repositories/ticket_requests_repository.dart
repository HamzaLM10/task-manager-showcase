import '../../../../core/error/result.dart';
import '../../../members/domain/entities/cached_list.dart';
import '../entities/ticket_filter.dart';
import '../entities/ticket_request.dart';

abstract class TicketRequestsRepository {
  /// آخر قائمة (بلا بحث ولا فلتر) محفوظة محلياً، أو null.
  Future<CachedList<TicketRequest>?> getCachedTickets();

  Future<Result<List<TicketRequest>>> getTickets({
    String? search,
    TicketFilter filter = const TicketFilter(),
  });

  Future<Result<TicketRequest>> getTicket(int id);

  /// موافقة أو رفض. [ticket] هو النسخة الحالية: إن غابت علاقة في استجابة
  /// السيرفر (مقدّم الطلب أو المسؤولون) نُبقي القديمة بدل أن تفرغ.
  Future<Result<TicketRequest>> review({
    required TicketRequest ticket,
    required bool approve,
    String? rejectionReason,
  });

  /// يستبدل المسؤولين عن الطلب بالقائمة المعطاة.
  Future<Result<TicketRequest>> assign({
    required TicketRequest ticket,
    required List<int> assigneeIds,
    String? note,
  });
}
