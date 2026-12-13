import 'package:equatable/equatable.dart';

import '../../../../core/error/failures.dart';
import '../../../members/domain/entities/member.dart';
import '../../domain/entities/permission_catalog.dart';
import '../../domain/entities/role.dart';

sealed class RoleDetailsState extends Equatable {
  const RoleDetailsState();

  @override
  List<Object?> get props => const [];
}

final class RoleDetailsLoading extends RoleDetailsState {
  const RoleDetailsLoading();
}

final class RoleDetailsFailed extends RoleDetailsState {
  const RoleDetailsFailed(this.failure);

  final Failure failure;

  @override
  List<Object?> get props => [failure];
}

final class RoleDetailsLoaded extends RoleDetailsState {
  const RoleDetailsLoaded({
    required this.role,
    required this.roles,
    required this.catalog,
    this.members,
  });

  final Role role;

  /// كل أدوار الشركة (للمسار والأدوار الفرعية).
  final List<Role> roles;

  /// null إن تعذّر جلب الكتالوج (نعرض الأكواد بلا تجميع).
  final PermissionCatalog? catalog;

  /// الأعضاء المعيّنون. null = ما زالوا يُحمَّلون.
  final List<Member>? members;

  RoleDetailsLoaded copyWith({List<Member>? members}) {
    return RoleDetailsLoaded(
      role: role,
      roles: roles,
      catalog: catalog,
      members: members ?? this.members,
    );
  }

  @override
  List<Object?> get props => [role, roles, catalog, members];
}
