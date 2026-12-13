import 'package:equatable/equatable.dart';

/// إشارة مختصرة لمسمى وظيفي داخل عضو أو دعوة (id + name فقط).
class PositionRef extends Equatable {
  const PositionRef({required this.id, required this.name});

  final int id;
  final String name;

  @override
  List<Object?> get props => [id, name];
}

class Position extends Equatable {
  const Position({
    required this.id,
    required this.name,
    required this.isActive,
    this.createdAt,
  });

  final int id;
  final String name;
  final bool isActive;
  final DateTime? createdAt;

  @override
  List<Object?> get props => [id, name, isActive, createdAt];
}
