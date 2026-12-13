import '../../../../core/network/api_client.dart';

typedef Json = Map<String, dynamic>;

class NotificationsPageJson {
  const NotificationsPageJson({required this.items, required this.hasNext});

  final List<Json> items;
  final bool hasNext;
}

class NotificationsRemoteDataSource {
  const NotificationsRemoteDataSource(this._api);

  final ApiClient _api;

  /// الـ spec يوثّق per_page فقط، لكن الاستجابة فيها pagination ونفس نمط بقية
  /// القوائم (page يعمل في المشاريع والمهام)، فنرسل page أيضاً.
  Future<NotificationsPageJson> fetchPage(int page, {int perPage = 30}) async {
    final response = await _api.get(
      '/notifications',
      queryParameters: {'per_page': perPage, 'page': page},
    );
    final data = response.data;
    final items = data is List ? data.whereType<Json>().toList() : <Json>[];
    return NotificationsPageJson(
      items: items,
      hasNext: response.pagination?.hasNextPage ?? false,
    );
  }

  Future<void> markRead(String id) async {
    await _api.patch('/notifications/${Uri.encodeComponent(id)}/read');
  }

  Future<void> markAllRead() async {
    await _api.patch('/notifications/read-all');
  }

  Future<int> fetchUnreadCount() async {
    final response = await _api.get('/notifications/unread-count');
    final data = response.data;
    if (data is Map<String, dynamic>) {
      return (data['unread_count'] as num?)?.toInt() ?? 0;
    }
    return 0;
  }
}
