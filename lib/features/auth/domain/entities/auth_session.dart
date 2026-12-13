import 'package:equatable/equatable.dart';

import '../../../../core/auth/auth_tokens.dart';
import 'tenant.dart';
import 'user.dart';

class AuthSession extends Equatable {
  const AuthSession({
    required this.user,
    required this.tenant,
    required this.tokens,
  });

  final User user;
  final Tenant tenant;
  final AuthTokens tokens;

  @override
  List<Object?> get props => [user, tenant, tokens];
}
