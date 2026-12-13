import 'package:equatable/equatable.dart';

enum UserRole {
  manager,
  employee,
  other;

  static UserRole fromApi(String? value) {
    return switch (value) {
      'manager' => UserRole.manager,
      'employee' => UserRole.employee,
      _ => UserRole.other,
    };
  }
}

class Position extends Equatable {
  const Position({required this.id, required this.name});

  final int id;
  final String name;

  @override
  List<Object?> get props => [id, name];
}

class User extends Equatable {
  const User({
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

  final int id;
  final String name;
  final UserRole role;
  final bool isActive;
  final String? professionalTitle;
  final String? professionalTitleEn;
  final String? email;
  final String? avatarUrl;
  final Position? position;

  bool get isManager => role == UserRole.manager;

  @override
  List<Object?> get props => [
        id,
        name,
        role,
        isActive,
        professionalTitle,
        professionalTitleEn,
        email,
        avatarUrl,
        position,
      ];
}
