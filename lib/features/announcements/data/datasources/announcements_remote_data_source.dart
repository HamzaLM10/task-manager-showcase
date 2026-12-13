import '../../../../core/error/exceptions.dart';
import '../../../../core/network/api_client.dart';
import '../../domain/entities/announcement.dart';

/// استدعاءات التعاميم. تُرجع JSON خاماً.
class AnnouncementsRemoteDataSource {
  const AnnouncementsRemoteDataSource(this._client);

  final ApiClient _client;

  static const int _perPage = 100;
  static const int _maxPages = 10;

  Future<List<Map<String, dynamic>>> fetchAnnouncements() {
    return _fetchAll('/announcements');
  }

  Future<List<Map<String, dynamic>>> fetchRecipients(int id) {
    return _fetchAll('/announcements/$id/recipients');
  }

  Future<Map<String, dynamic>> fetchAnnouncement(int id) async {
    final response = await _client.get('/announcements/$id');
    return _asMap(response.data);
  }

  /// employee_ids تُرسل فقط مع selected_employees.
  Future<Map<String, dynamic>> createAnnouncement(
    AnnouncementDraft draft,
  ) async {
    final body = <String, dynamic>{
      'title': draft.title,
      'body': draft.body,
      'recipient_mode': draft.audience.apiValue,
      if (draft.audience == AnnouncementAudience.selectedEmployees)
        'employee_ids': draft.employeeIds,
    };
    final response = await _client.post('/announcements', data: body);
    return _asMap(response.data);
  }

  Future<Map<String, dynamic>> updateAnnouncement(
    int id, {
    required String title,
    required String body,
  }) async {
    final response = await _client.patch(
      '/announcements/$id',
      data: {'title': title, 'body': body},
    );
    return _asMap(response.data);
  }

  Future<void> deleteAnnouncement(int id) async {
    await _client.delete('/announcements/$id');
  }

  Future<List<Map<String, dynamic>>> _fetchAll(String path) async {
    final items = <Map<String, dynamic>>[];
    for (var page = 1; page <= _maxPages; page++) {
      final response = await _client.get(
        path,
        queryParameters: {'per_page': _perPage, 'page': page},
      );
      final data = response.data;
      if (data is! List) {
        throw const UnknownException();
      }
      items.addAll(data.whereType<Map<String, dynamic>>());
      final pagination = response.pagination;
      if (pagination == null || !pagination.hasNextPage) {
        break;
      }
    }
    return items;
  }

  Map<String, dynamic> _asMap(Object? data) {
    if (data is! Map<String, dynamic>) {
      throw const UnknownException();
    }
    return data;
  }
}
