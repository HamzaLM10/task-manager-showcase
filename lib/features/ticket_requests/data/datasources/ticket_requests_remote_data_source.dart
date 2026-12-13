import '../../../../core/error/exceptions.dart';
import '../../../../core/network/api_client.dart';
import '../../domain/entities/ticket_filter.dart';

/// كل استدعاءات /ticket-requests التي يحتاجها المدير. تُرجع JSON خاماً.
class TicketRequestsRemoteDataSource {
  const TicketRequestsRemoteDataSource(this._client);

  final ApiClient _client;

  static const int _perPage = 100;
  static const int _maxPages = 10;

  /// يجلب كل الصفحات. معامل page غير موثّق في الـ spec، فنتوقف إن لم تأتِ
  /// صفحة بعناصر جديدة (حماية من تكرار نفس الصفحة إن تجاهله السيرفر).
  Future<List<Map<String, dynamic>>> fetchTickets({
    String? search,
    TicketFilter filter = const TicketFilter(),
  }) async {
    final byId = <int, Map<String, dynamic>>{};
    for (var page = 1; page <= _maxPages; page++) {
      final response = await _client.get(
        '/ticket-requests',
        queryParameters: {
          'per_page': _perPage,
          'page': page,
          if (search != null && search.isNotEmpty) 'search': search,
          if (filter.scope != TicketScope.all) 'type': filter.scope.apiValue,
          if (filter.userId != null) 'user_id': filter.userId,
        },
      );
      var added = 0;
      for (final item in _asList(response.data)) {
        final id = item['id'];
        if (id is int && !byId.containsKey(id)) {
          byId[id] = item;
          added++;
        }
      }
      final pagination = response.pagination;
      if (added == 0 || pagination == null || !pagination.hasNextPage) {
        break;
      }
    }
    return byId.values.toList();
  }

  Future<Map<String, dynamic>> fetchTicket(int id) async {
    final response = await _client.get('/ticket-requests/$id');
    return _asMap(response.data);
  }

  /// PATCH /ticket-requests/{id}/review: status = approved | rejected، و
  /// rejection_reason اختياري ويُرسل مع الرفض فقط.
  Future<Map<String, dynamic>> review(
    int id, {
    required bool approve,
    String? rejectionReason,
  }) async {
    final reason = rejectionReason?.trim();
    final response = await _client.patch(
      '/ticket-requests/$id/review',
      data: {
        'status': approve ? 'approved' : 'rejected',
        if (!approve && reason != null && reason.isNotEmpty)
          'rejection_reason': reason,
      },
    );
    return _asMap(response.data);
  }

  /// PATCH /ticket-requests/{id}/assign: assignee_ids (واحد على الأقل) و
  /// note اختياري (حتى 1000 حرف).
  Future<Map<String, dynamic>> assign(
    int id, {
    required List<int> assigneeIds,
    String? note,
  }) async {
    final trimmed = note?.trim();
    final response = await _client.patch(
      '/ticket-requests/$id/assign',
      data: {
        'assignee_ids': assigneeIds,
        if (trimmed != null && trimmed.isNotEmpty) 'note': trimmed,
      },
    );
    return _asMap(response.data);
  }

  List<Map<String, dynamic>> _asList(Object? data) {
    if (data is! List) {
      throw const UnknownException();
    }
    return data.whereType<Map<String, dynamic>>().toList();
  }

  Map<String, dynamic> _asMap(Object? data) {
    if (data is! Map<String, dynamic>) {
      throw const UnknownException();
    }
    return data;
  }
}
