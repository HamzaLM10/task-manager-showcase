import '../../../../core/error/exceptions.dart';
import '../../../../core/network/api_client.dart';

/// استدعاءات تقارير العمل (قراءة فقط: المدير يراجع تقارير الموظفين).
/// تُرجع JSON خاماً.
class WorkReportsRemoteDataSource {
  const WorkReportsRemoteDataSource(this._client);

  final ApiClient _client;

  static const int _perPage = 100;
  static const int _maxPages = 10;

  /// كل الصفحات (حتى 1000 تقرير) بلا تكرار.
  Future<List<Map<String, dynamic>>> fetchReports({String? search}) async {
    final items = <Map<String, dynamic>>[];
    final seen = <int>{};
    final term = search?.trim() ?? '';
    for (var page = 1; page <= _maxPages; page++) {
      final response = await _client.get(
        '/work-reports',
        queryParameters: {
          'per_page': _perPage,
          'page': page,
          if (term.isNotEmpty) 'search': term,
        },
      );
      final data = response.data;
      if (data is! List) {
        throw const UnknownException();
      }
      for (final item in data) {
        if (item is Map<String, dynamic> && seen.add(item['id'] as int? ?? 0)) {
          items.add(item);
        }
      }
      final pagination = response.pagination;
      if (pagination == null || !pagination.hasNextPage) {
        break;
      }
    }
    return items;
  }

  Future<Map<String, dynamic>> fetchReport(int id) async {
    final response = await _client.get('/work-reports/$id');
    final data = response.data;
    if (data is! Map<String, dynamic>) {
      throw const UnknownException();
    }
    return data;
  }
}
