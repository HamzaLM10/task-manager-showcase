import '../../../../core/network/api_client.dart';

class DashboardRemoteDataSource {
  const DashboardRemoteDataSource(this._api);

  final ApiClient _api;

  Future<Map<String, dynamic>> fetchStatisticsJson() async {
    final response = await _api.get('/dashboard/statistics');
    final data = response.data;
    return data is Map<String, dynamic> ? data : const <String, dynamic>{};
  }

  /// الـ API لا يدعم الفرز حسب تاريخ الانتهاء، فنجلب أول دفعة ونفرز محلياً.
  Future<List<Map<String, dynamic>>> fetchTasksJson({
    int perPage = 100,
  }) async {
    final response = await _api.get(
      '/tasks',
      queryParameters: {'per_page': perPage},
    );
    final data = response.data;
    if (data is! List) {
      return const [];
    }
    return data.whereType<Map<String, dynamic>>().toList();
  }

  Future<int> fetchUnreadNotificationsCount() async {
    final response = await _api.get('/notifications/unread-count');
    final data = response.data;
    if (data is Map<String, dynamic>) {
      return (data['unread_count'] as num?)?.toInt() ?? 0;
    }
    return 0;
  }
}