import '../../../../core/error/result.dart';
import '../entities/auth_session.dart';
import '../entities/tenant.dart';

abstract interface class AuthRepository {
  Future<bool> hasStoredSession();

  Future<Result<AuthSession>> login({
    String? email,
    String? phone,
    required String password,
  });

  Future<Result<AuthSession>> restoreSession();

  Future<Result<Tenant>> refreshTenant();

  Future<Result<void>> logout();
}
