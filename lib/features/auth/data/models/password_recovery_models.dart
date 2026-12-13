/// شكل data في POST /auth/forgot-password/options.
/// لا نستعمل json_serializable هنا لأن الشكل صغير وثابت، مثل
/// auth_response_models.
class RecoveryOptionsModel {
  const RecoveryOptionsModel({
    required this.token,
    required this.expiresIn,
    required this.options,
  });

  factory RecoveryOptionsModel.fromJson(Map<String, dynamic> json) {
    final rawOptions = json['options'];
    return RecoveryOptionsModel(
      token: json['recovery_token'] as String,
      expiresIn: json['expires_in'] as int? ?? 0,
      options: rawOptions is List
          ? rawOptions
                .whereType<Map<String, dynamic>>()
                .map(RecoveryOptionModel.fromJson)
                .toList()
          : const [],
    );
  }

  final String token;
  final int expiresIn;
  final List<RecoveryOptionModel> options;
}

class RecoveryOptionModel {
  const RecoveryOptionModel({
    required this.id,
    required this.channel,
    required this.masked,
  });

  factory RecoveryOptionModel.fromJson(Map<String, dynamic> json) {
    return RecoveryOptionModel(
      id: json['id'] as String,
      channel: json['channel'] as String?,
      masked: json['masked'] as String? ?? '',
    );
  }

  final String id;
  final String? channel;
  final String masked;
}
