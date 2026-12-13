import 'package:equatable/equatable.dart';

/// دور في هيكل الشركة. الشجرة مسطّحة في الاستجابة وتُبنى من [parentId].
class Role extends Equatable {
  const Role({
    required this.id,
    required this.name,
    this.description,
    this.parentId,
    this.permissions = const [],
    this.usersCount = 0,
  });

  final int id;
  final String name;
  final String? description;
  final int? parentId;
  final List<String> permissions;
  final int usersCount;

  @override
  List<Object?> get props => [
        id,
        name,
        description,
        parentId,
        permissions,
        usersCount,
      ];
}

/// إشارة مختصرة لدور داخل صلاحيات عضو (id + name فقط).
class RoleRef extends Equatable {
  const RoleRef({required this.id, required this.name});

  final int id;
  final String name;

  @override
  List<Object?> get props => [id, name];
}

/// صلاحيات عضو: أدواره فقط تهمّنا هنا (لتعيين الأعضاء للأدوار).
class MemberAccess extends Equatable {
  const MemberAccess({
    required this.userId,
    required this.isOwner,
    required this.roles,
  });

  final int userId;
  final bool isOwner;
  final List<RoleRef> roles;

  @override
  List<Object?> get props => [userId, isOwner, roles];
}

/// ما يُرسل عند إنشاء أو تعديل دور.
class RoleDraft extends Equatable {
  const RoleDraft({
    required this.name,
    this.description = '',
    this.parentId,
    this.permissions = const [],
  });

  final String name;
  final String description;
  final int? parentId;
  final List<String> permissions;

  @override
  List<Object?> get props => [name, description, parentId, permissions];
}
