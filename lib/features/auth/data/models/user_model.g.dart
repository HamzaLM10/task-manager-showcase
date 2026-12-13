// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'user_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

PositionModel _$PositionModelFromJson(Map<String, dynamic> json) =>
    PositionModel(
      id: (json['id'] as num).toInt(),
      name: json['name'] as String,
    );

UserModel _$UserModelFromJson(Map<String, dynamic> json) => UserModel(
  id: (json['id'] as num).toInt(),
  name: json['name'] as String,
  role: json['role'] as String,
  isActive: json['is_active'] as bool,
  professionalTitle: json['professional_title'] as String?,
  professionalTitleEn: json['professional_title_en'] as String?,
  email: json['email'] as String?,
  avatarUrl: json['avatar_url'] as String?,
  position: json['position'] == null
      ? null
      : PositionModel.fromJson(json['position'] as Map<String, dynamic>),
);
