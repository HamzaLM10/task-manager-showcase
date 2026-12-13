// ignore_for_file: prefer_initializing_formals
import 'package:dio/dio.dart';

import '../../../../core/error/exceptions.dart';
import '../../../../core/network/api_client.dart';
import '../../../../core/network/api_response.dart';
import '../models/auth_response_models.dart';

class AuthRemoteDataSource {
  AuthRemoteDataSource({
    required ApiClient authorizedApi,
    required ApiClient plainApi,
  }) : _authorizedApi = authorizedApi,
       _plainApi = plainApi;

  final ApiClient _authorizedApi;
  final ApiClient _plainApi;

  Future<LoginResponseModel> login({
    String? email,
    String? phone,
    required String password,
  }) async {
    final response = await _plainApi.post(
      '/auth/login',
      data: {
        if (email != null) 'email': email,
        if (phone != null) 'phone': phone,
        'password': password,
      },
    );
    if (response.statusCode == 202) {
      throw UnknownException(response.message);
    }
    return LoginResponseModel.fromJson(_dataMap(response));
  }

  /// [pushToken] (FCM) يجعل السيرفر يوقف إشعارات هذا المستخدم لهذا الجهاز.
  Future<void> logout({String? pushToken}) async {
    await _authorizedApi.post(
      '/auth/logout',
      data: <String, dynamic>{if (pushToken != null) 'push_token': pushToken},
    );
  }

  Future<void> revokeToken(String accessToken) async {
    await _plainApi.post(
      '/auth/logout',
      data: <String, dynamic>{},
      options: Options(headers: {'Authorization': 'Bearer $accessToken'}),
    );
  }

  Future<MeResponseModel> fetchMe() async {
    final response = await _authorizedApi.get('/auth/me');
    return MeResponseModel.fromJson(_dataMap(response));
  }

  Future<Map<String, dynamic>> fetchTenantJson() async {
    final response = await _authorizedApi.get('/tenant');
    return _dataMap(response);
  }

  Map<String, dynamic> _dataMap(ApiResponse response) {
    final data = response.data;
    if (data is Map<String, dynamic>) {
      return data;
    }
    throw UnknownException(response.message);
  }
}
