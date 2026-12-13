import 'package:json_annotation/json_annotation.dart';

part 'user_model.g.dart';

@JsonSerializable(createToJson: false)
class PositionModel {
  const PositionModel({required this.id, required this.name});

  factory PositionModel.fromJson(Map<String, dynamic> json) =>
      _$PositionModelFromJson(json);

  final int id;
  final String name;
}

@JsonSerializable(createToJson: false)
class UserModel {
  const UserModel({
    required this.id,
    required this.name,
    required this.role,
    required this.isActive,
    this.professionalTitle,
    this.professionalTitleEn,
    this.email,
    this.avatarUrl,
    this.position,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) =>
      _$UserModelFromJson(json);

  final int id;
  final String name;
  final String role;
  @JsonKey(name: 'is_active')
  final bool isActive;
  @JsonKey(name: 'professional_title')
  final String? professionalTitle;
  @JsonKey(name: 'professional_title_en')
  final String? professionalTitleEn;
  final String? email;
  @JsonKey(name: 'avatar_url')
  final String? avatarUrl;
  final PositionModel? position;
}
