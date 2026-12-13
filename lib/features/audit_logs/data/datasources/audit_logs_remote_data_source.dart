import '../../../../core/error/exceptions.dart';
import '../../../../core/network/api_client.dart';
import '../../domain/entities/audit_log.dart';

typedef AuditLogsPageJson = ({List<Map<String, dynamic>> items, bool hasNext});

class AuditLogsRemoteDataSource {
  const AuditLogsRemoteDataSource(this._client);

  final ApiClient _client;

  static const int perPage = 30;

  /// صفحة واحدة (الأحدث أولاً من السيرفر). التحميل المتتابع من الـ cubit بدل
  /// جلب كل السجلات دفعة واحدة (قد تبلغ آلاف الأسطر خلال 60 يوماً).
  Future<AuditLogsPageJson> fetchPage({
    required int page,
    required AuditLogFilter filter,
  }) async {
    final response = await _client.get(
      '/audit-logs',
      queryParameters: {
        'per_page': perPage,
        'page': page,
        if (filter.action != null) 'action': filter.action,
        if (filter.subjectType != null) 'subject_type': filter.subjectType,
        if (filter.dateFrom != null) 'date_from': _day(filter.dateFrom!),
        if (filter.dateTo != null) 'date_to': _day(filter.dateTo!),
      },
    );
    final data = response.data;
    if (data is! List) {
      throw const UnknownException();
    }
    return (
      items: data.whereType<Map<String, dynamic>>().toList(growable: false),
      hasNext: response.pagination?.hasNextPage ?? false,
    );
  }

  String _day(DateTime value) {
    String two(int n) => n.toString().padLeft(2, '0');
    return '${value.year}-${two(value.month)}-${two(value.day)}';
  }
}
