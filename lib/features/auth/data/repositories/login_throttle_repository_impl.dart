// ignore_for_file: prefer_initializing_formals
import '../../domain/entities/login_throttle.dart';
import '../../domain/repositories/login_throttle_repository.dart';
import '../datasources/login_throttle_local_data_source.dart';

class LoginThrottleRepositoryImpl implements LoginThrottleRepository {
  LoginThrottleRepositoryImpl({required LoginThrottleLocalDataSource local})
    : _local = local;

  final LoginThrottleLocalDataSource _local;

  @override
  Future<LoginThrottle> read(String identifier) async {
    final stored = await _local.read(identifier) ?? const LoginThrottle();
    if (stored.isStaleAt(DateTime.now())) {
      await _local.delete(identifier);
      return const LoginThrottle();
    }
    return stored;
  }

  @override
  Future<LoginThrottle> registerFailure(String identifier) async {
    final current = await read(identifier);
    final next = current.registerFailure(DateTime.now());
    await _local.write(identifier, next);
    return next;
  }

  @override
  Future<LoginThrottle> lockFor(String identifier, Duration duration) async {
    final current = await read(identifier);
    final next = current.lockFor(DateTime.now(), duration);
    await _local.write(identifier, next);
    return next;
  }

  @override
  Future<void> reset(String identifier) => _local.delete(identifier);
}
