import '../../../../core/error/result.dart';
import '../entities/tenant.dart';
import '../repositories/auth_repository.dart';

class RefreshTenantUseCase {
  const RefreshTenantUseCase(this._repository);

  final AuthRepository _repository;

  Future<Result<Tenant>> call() => _repository.refreshTenant();
}
