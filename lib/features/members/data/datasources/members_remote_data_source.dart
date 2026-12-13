import '../../../../core/error/exceptions.dart';
import '../../../../core/network/api_client.dart';

typedef Json = Map<String, dynamic>;

/// كل استدعاءات الأعضاء والمسميات والدعوات. تُرجع JSON خاماً، والتحويل
/// إلى entities مسؤولية الـ repository.
class MembersRemoteDataSource {
  const MembersRemoteDataSource(this._client);

  final ApiClient _client;

  static const int _perPage = 100;
  static const int _maxPages = 20;

  // الأعضاء. /users لا يوثّق page، لذلك نجلب أول 100 فقط.

  Future<List<Json>> fetchUsers({
    String? search,
    String? role,
    bool? isActive,
  }) async {
    final response = await _client.get(
      '/users',
      queryParameters: {
        'per_page': _perPage,
        if (search != null && search.isNotEmpty) 'search': search,
        if (role != null) 'role': role,
        // Laravel boolean يقبل 1/0 ولا يقبل النص true/false.
        if (isActive != null) 'is_active': isActive ? 1 : 0,
      },
    );
    return _asList(response.data);
  }

  Future<Json> updateUserPosition(int userId, int? positionId) async {
    final response = await _client.patch(
      '/users/$userId/position',
      data: {'position_id': positionId},
    );
    return _asMap(response.data);
  }

  Future<Json> updateUserActive(int userId, bool isActive) async {
    final response = await _client.patch(
      '/users/$userId/active',
      data: {'is_active': isActive},
    );
    return _asMap(response.data);
  }

  Future<void> deleteUser(int userId) async {
    await _client.delete('/users/$userId');
  }

  // المسميات الوظيفية.

  Future<List<Json>> fetchPositions() => _fetchAllPages('/positions');

  Future<Json> createPosition(String name, bool isActive) async {
    final response = await _client.post(
      '/positions',
      data: {'name': name, 'is_active': isActive},
    );
    return _asMap(response.data);
  }

  Future<Json> updatePosition(int id, {String? name, bool? isActive}) async {
    final response = await _client.patch(
      '/positions/$id',
      data: {
        if (name != null) 'name': name,
        if (isActive != null) 'is_active': isActive,
      },
    );
    return _asMap(response.data);
  }

  // الدعوات.

  Future<List<Json>> fetchInvitations() => _fetchAllPages('/invitations');

  /// يعيد السيرفر نصاً في data وليس كائن الدعوة، لذلك لا نُرجع شيئاً.
  Future<void> sendInvitation({
    required String channel,
    String? email,
    String? phone,
    required int positionId,
    required List<int> roleIds,
  }) async {
    await _client.post(
      '/invitations',
      data: {
        'channel': channel,
        if (email != null) 'email': email,
        if (phone != null) 'phone': phone,
        'position_id': positionId,
        'role_ids': roleIds,
      },
    );
  }

  Future<Json> revokeInvitation(int id) async {
    final response = await _client.post('/invitations/$id/revoke');
    return _asMap(response.data);
  }

  Future<List<Json>> _fetchAllPages(String path) async {
    final items = <Json>[];
    for (var page = 1; page <= _maxPages; page++) {
      final response = await _client.get(
        path,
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

  List<Json> _asList(Object? data) {
    if (data is! List) {
      throw const UnknownException();
    }
    return data.whereType<Json>().toList();
  }

  Json _asMap(Object? data) {
    if (data is! Json) {
      throw const UnknownException();
    }
    return data;
  }
}
