// ignore_for_file: prefer_initializing_formals
import '../../../../core/error/exceptions.dart';
import '../../../../core/network/api_client.dart';
import '../../../../core/network/api_response.dart';
import '../models/password_recovery_models.dart';

/// كل مسارات الاستعادة عامة (بلا token)، لذلك تمر عبر الـ plain ApiClient.
class PasswordRecoveryRemoteDataSource {
  PasswordRecoveryRemoteDataSource({required ApiClient plainApi})
    : _api = plainApi;

  final ApiClient _api;

  Future<RecoveryOptionsModel> requestOptions({
    String? email,
    String? phone,
  }) async {
    final response = await _api.post(
      '/auth/forgot-password/options',
      data: {
        if (email != null) 'email': email,
        if (phone != null) 'phone': phone,
      },
    );
    return RecoveryOptionsModel.fromJson(_dataMap(response));
  }

  Future<String> sendCode({
    required String recoveryToken,
    required String optionId,
  }) async {
    final response = await _api.post(
      '/auth/forgot-password',
      data: {'recovery_token': recoveryToken, 'option_id': optionId},
    );
    return _resetReference(response);
  }

  Future<String> resend(String resetReference) async {
    final response = await _api.post(
      '/auth/forgot-password/resend',
      data: {'reset_reference': resetReference},
    );
    return _resetReference(response);
  }

  Future<void> reset({
    required String resetReference,
    required String code,
    required String password,
  }) async {
    await _api.post(
      '/auth/reset-password',
      data: {
        'reset_reference': resetReference,
        'code': code,
        'password': password,
        'password_confirmation': password,
      },
    );
  }

  Map<String, dynamic> _dataMap(ApiResponse response) {
    final data = response.data;
    if (data is Map<String, dynamic>) {
      return data;
    }
    throw UnknownException(response.message);
  }

  String _resetReference(ApiResponse response) {
    final reference = _dataMap(response)['reset_reference'];
    if (reference is String && reference.isNotEmpty) {
      return reference;
    }
    throw UnknownException(response.message);
  }
}
