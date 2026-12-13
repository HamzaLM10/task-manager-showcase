import 'package:equatable/equatable.dart';

class AuthTokens extends Equatable {
  const AuthTokens({
    required this.accessToken,
    required this.refreshToken,
    this.accessTokenExpiresAt,
    this.refreshTokenExpiresAt,
  });

  factory AuthTokens.fromJson(Map<String, dynamic> json) {
    return AuthTokens(
      accessToken: json['token'] as String,
      refreshToken: json['refresh_token'] as String,
      accessTokenExpiresAt: DateTime.tryParse(
        json['token_expires_at'] as String? ?? '',
      ),
      refreshTokenExpiresAt: DateTime.tryParse(
        json['refresh_token_expires_at'] as String? ?? '',
      ),
    );
  }

  final String accessToken;
  final String refreshToken;
  final DateTime? accessTokenExpiresAt;
  final DateTime? refreshTokenExpiresAt;

  Map<String, dynamic> toJson() {
    return {
      'token': accessToken,
      'refresh_token': refreshToken,
      'token_expires_at': accessTokenExpiresAt?.toIso8601String(),
      'refresh_token_expires_at': refreshTokenExpiresAt?.toIso8601String(),
    };
  }

  @override
  List<Object?> get props => [
        accessToken,
        refreshToken,
        accessTokenExpiresAt,
        refreshTokenExpiresAt,
      ];
}