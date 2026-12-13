import '../../../../core/auth/auth_tokens.dart';
import 'tenant_model.dart';
import 'user_model.dart';

/// شكل data في POST /auth/login. لا نستعمل json_serializable هنا لأن
/// الـ tokens يقرؤها AuthTokens الموجود أصلاً من نفس الـ map.
class LoginResponseModel {
  const LoginResponseModel({
    required this.user,
    required this.tokens,
    required this.profileJson,
    this.tenant,
  });

  factory LoginResponseModel.fromJson(Map<String, dynamic> json) {
    final tenantJson = json['tenant'];
    return LoginResponseModel(
      user: UserModel.fromJson(json['user'] as Map<String, dynamic>),
      tenant: tenantJson == null
          ? null
          : TenantModel.fromJson(tenantJson as Map<String, dynamic>),
      tokens: AuthTokens.fromJson(json),
      profileJson: {'user': json['user'], 'tenant': json['tenant']},
    );
  }

  final UserModel user;
  final TenantModel? tenant;
  final AuthTokens tokens;

  /// الجزء القابل للتخزين محلياً (user و tenant)، دون الـ tokens.
  final Map<String, dynamic> profileJson;
}

/// شكل data في GET /auth/me.
class MeResponseModel {
  const MeResponseModel({
    required this.user,
    required this.profileJson,
    this.tenant,
  });

  factory MeResponseModel.fromJson(Map<String, dynamic> json) {
    final tenantJson = json['tenant'];
    return MeResponseModel(
      user: UserModel.fromJson(json['user'] as Map<String, dynamic>),
      tenant: tenantJson == null
          ? null
          : TenantModel.fromJson(tenantJson as Map<String, dynamic>),
      profileJson: {'user': json['user'], 'tenant': json['tenant']},
    );
  }

  final UserModel user;
  final TenantModel? tenant;
  final Map<String, dynamic> profileJson;
}