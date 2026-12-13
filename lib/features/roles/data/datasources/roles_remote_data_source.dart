import '../../../../core/error/exceptions.dart';
import '../../../../core/network/api_client.dart';

/// كل استدعاءات الأدوار والصلاحيات. تُرجع JSON خاماً.
class RolesRemoteDataSource {
  const RolesRemoteDataSource(this._client);

  final ApiClient _client;

  static const int _perPage = 100;
  static const int _maxPages = 10;

  Future<List<Map<String, dynamic>>> fetchRoles() async {
    final items = <Map<String, dynamic>>[];
    for (var page = 1; page <= _maxPages; page++) {
      final response = await _client.get(
        '/roles',
        queryParameters: {'per_page': _perPage, 'page': page},
      );
      items.addAll(_asList(response.data));
      final pagination = response.pagination;
      if (pagination == null || !pagination.hasNextPage) {
        break;
      }
    }
    return items;
  }

  Future<List<dynamic>> fetchCatalog() async {
    final response = await _client.get('/permissions');
    final data = response.data;
    if (data is! List) {
      throw const UnknownException();
    }
    return data;
  }

  /// نفس جسم الموقع: description = null عند الفراغ، و parent_id رقم أو null.
  Future<Map<String, dynamic>> createRole(Map<String, dynamic> body) async {
    final response = await _client.post('/roles', data: body);
    return _asMap(response.data);
  }

  Future<Map<String, dynamic>> updateRole(
    int id,
    Map<String, dynamic> body,
  ) async {
    final response = await _client.put('/roles/$id', data: body);
    return _asMap(response.data);
  }

  Future<void> deleteRole(int id) async {
    await _client.delete('/roles/$id');
  }

  Future<Map<String, dynamic>> fetchAccess(int userId) async {
    final response = await _client.get('/users/$userId/permissions');
    return _asMap(response.data);
  }

  Future<Map<String, dynamic>> updateUserRoles(
    int userId,
    List<int> roleIds,
  ) async {
    final response = await _client.put(
      '/users/$userId/roles',
      data: {'role_ids': roleIds},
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
