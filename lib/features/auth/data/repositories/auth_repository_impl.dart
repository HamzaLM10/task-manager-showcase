// ignore_for_file: prefer_initializing_formals
import '../../../../core/auth/auth_tokens.dart';
import '../../../../core/auth/token_storage.dart';
import '../../../../core/error/exceptions.dart';
import '../../../../core/error/result.dart';
import '../../../../core/notifications/push_token_provider.dart';
import '../../domain/entities/auth_session.dart';
import '../../domain/entities/tenant.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_local_data_source.dart';
import '../datasources/auth_remote_data_source.dart';
import '../mappers/auth_mappers.dart';
import '../models/auth_response_models.dart';
import '../models/tenant_model.dart';

class AuthRepositoryImpl implements AuthRepository {
  AuthRepositoryImpl({
    required AuthRemoteDataSource remote,
    required AuthLocalDataSource local,
    required TokenStorage tokenStorage,
    PushTokenProvider? pushTokens,
  })  : _remote = remote,
        _local = local,
        _tokenStorage = tokenStorage,
        _pushTokens = pushTokens;

  final AuthRemoteDataSource _remote;
  final AuthLocalDataSource _local;
  final TokenStorage _tokenStorage;
  final PushTokenProvider? _pushTokens;

  @override
  Future<bool> hasStoredSession() async {
    return await _tokenStorage.read() != null;
  }

  @override
  Future<Result<AuthSession>> login({
    String? email,
    String? phone,
    required String password,
  }) {
    return guardResult(() async {
      final response = await _remote.login(
        email: email,
        phone: phone,
        password: password,
      );
      final user = response.user.toEntity();
      final tenant = response.tenant;

      if (!user.isManager || tenant == null) {
        await _revokeQuietly(response.tokens.accessToken);
        throw const ForbiddenException();
      }

      await _tokenStorage.save(response.tokens);
      await _saveQuietly(() => _local.saveProfile(response.profileJson));
      return AuthSession(
        user: user,
        tenant: tenant.toEntity(),
        tokens: response.tokens,
      );
    });
  }

  @override
  Future<Result<AuthSession>> restoreSession() {
    return guardResult(() async {
      final tokens = await _tokenStorage.read();
      if (tokens == null) {
        throw const UnauthorizedException();
      }

      final MeResponseModel me;
      try {
        me = await _remote.fetchMe();
      } on AppException catch (error) {
        if (!_canRestoreOffline(error)) {
          rethrow;
        }
        return _restoreOffline(tokens, error);
      }

      final user = me.user.toEntity();
      final tenant = me.tenant;

      if (!user.isManager || tenant == null) {
        await _tokenStorage.clear();
        throw const ForbiddenException();
      }

      await _saveQuietly(() => _local.saveProfile(me.profileJson));
      final latestTokens = await _tokenStorage.read() ?? tokens;
      return AuthSession(
        user: user,
        tenant: tenant.toEntity(),
        tokens: latestTokens,
      );
    });
  }

  @override
  Future<Result<Tenant>> refreshTenant() {
    return guardResult(() async {
      final json = await _remote.fetchTenantJson();
      final tenant = TenantModel.fromJson(json).toEntity();
      await _saveQuietly(() => _local.updateTenant(json));
      return tenant;
    });
  }

  @override
  Future<Result<void>> logout() async {
    try {
      final pushToken = await _pushTokens?.currentToken();
      await _remote.logout(pushToken: pushToken);
    } on AppException {
      // الخروج المحلي يجب أن ينجح حتى لو فشل الاتصال بالسيرفر.
    } finally {
      await _tokenStorage.clear();
    }
    return const Success<void>(null);
  }

  /// الشبكة أو خطأ السيرفر (500 فأكثر) لا يعنيان أن الجلسة باطلة.
  static bool _canRestoreOffline(AppException error) {
    return error is NetworkException ||
        (error is ServerException && error.statusCode >= 500);
  }

  /// يبني الجلسة من آخر ملف مخزن. إن لم يوجد أو لم يصلح نرمي الخطأ الأصلي.
  Future<AuthSession> _restoreOffline(
    AuthTokens tokens,
    AppException cause,
  ) async {
    final cached = await _readProfileQuietly();
    final tenant = cached?.tenant;
    if (cached == null || tenant == null) {
      throw cause;
    }
    final user = cached.user.toEntity();
    if (!user.isManager) {
      throw cause;
    }
    return AuthSession(
      user: user,
      tenant: tenant.toEntity(),
      tokens: tokens,
    );
  }

  Future<MeResponseModel?> _readProfileQuietly() async {
    try {
      return await _local.readProfile();
    } catch (_) {
      // ملف تالف أو قاعدة غير متاحة: نتعامل معه كأنه غير موجود.
      return null;
    }
  }

  Future<void> _saveQuietly(Future<void> Function() action) async {
    try {
      await action();
    } catch (_) {
      // الكاش تحسين فقط، فنتجاهل الخطأ.
    }
  }

  Future<void> _revokeQuietly(String accessToken) async {
    try {
      await _remote.revokeToken(accessToken);
    } on AppException {
      // محاولة إلغاء الـ token بأفضل جهد فقط.
    }
  }
}