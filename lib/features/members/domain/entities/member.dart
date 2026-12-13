import 'package:equatable/equatable.dart';

import 'position.dart';

class Member extends Equatable {
  const Member({
    required this.id,
    required this.name,
    required this.role,
    required this.isActive,
    this.email,
    this.avatarUrl,
    this.position,
    this.createdAt,
  });

  final int id;
  final String name;
  final String? email;
  final String role;
  final bool isActive;
  final String? avatarUrl;
  final PositionRef? position;
  final DateTime? createdAt;

  @override
  List<Object?> get props => [
        id,
        name,
        email,
        role,
        isActive,
        avatarUrl,
        position,
        createdAt,
      ];
}
