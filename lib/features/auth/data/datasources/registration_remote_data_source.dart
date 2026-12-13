// ignore_for_file: prefer_initializing_formals
import '../../../../core/error/exceptions.dart';
import '../../../../core/network/api_client.dart';
import '../../domain/entities/registration_draft.dart';

/// كل مسارات التسجيل عامة (بلا token)، لذلك تمر عبر الـ plain ApiClient.
class RegistrationRemoteDataSource {
  RegistrationRemoteDataSource({required ApiClient plainApi})
    : _api = plainApi;

  final ApiClient _api;

  Future<String> register(RegistrationDraft draft) async {
    final response = await _api.post(
      '/company-registrations',
      data: {
        'verification_channel': draft.channel.apiValue,
        if (draft.channel == RegistrationChannel.email)
          'work_email': draft.email,
        if (draft.channel == RegistrationChannel.whatsapp)
          'phone': draft.phone,
        'password': draft.password,
        'password_confirmation': draft.password,
        'manager_name': draft.managerName,
        'company_name': draft.companyName,
        if (_hasText(draft.companyNameEn))
          'company_name_en': draft.companyNameEn,
      },
    );
    final data = response.data;
    if (data is Map<String, dynamic>) {
      final reference = data['registration_reference'];
      if (reference is String && reference.isNotEmpty) {
        return reference;
      }
    }
    throw UnknownException(response.message);
  }

  Future<void> verifyEmail({
    required String reference,
    required String code,
  }) async {
    await _api.post(
      '/company-registrations/verify-email',
      data: {'registration_reference': reference, 'code': code},
    );
  }

  Future<void> verifyWhatsapp({
    required String reference,
    required String otp,
  }) async {
    await _api.post(
      '/company-registrations/verify-whatsapp',
      data: {'registration_reference': reference, 'otp': otp},
    );
  }

  Future<void> resend(String reference) async {
    await _api.post(
      '/company-registrations/resend',
      data: {'registration_reference': reference},
    );
  }

  Future<void> submitAdminRequest(RegistrationDraft draft) async {
    await _api.post(
      '/company-registration-requests',
      data: {
        'manager_name': draft.managerName,
        'work_email': draft.email,
        if (_hasText(draft.phone)) 'phone': draft.phone,
        'company_name': draft.companyName,
        if (_hasText(draft.companyNameEn))
          'company_name_en': draft.companyNameEn,
        'team_size_range': draft.teamSize.apiValue,
      },
    );
  }

  bool _hasText(String? value) => value != null && value.trim().isNotEmpty;
}
