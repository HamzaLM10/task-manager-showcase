import '../../../../core/error/result.dart';
import '../../domain/entities/app_notification.dart';
import '../../domain/repositories/notifications_repository.dart';
import '../datasources/notifications_local_data_source.dart';
import '../datasources/notifications_remote_data_source.dart';
import '../mappers/notifications_mappers.dart';

class NotificationsRepositoryImpl implements NotificationsRepository {
  const NotificationsRepositoryImpl({
    required NotificationsRemoteDataSource remote,
    required NotificationsLocalDataSource local,
  })  : _remote = remote,
        _local = local;

  final NotificationsRemoteDataSource _remote;
  final NotificationsLocalDataSource _local;

  @override
  Future<CachedNotifications?> getCached() async {
    try {
      final cached = await _local.read();
      if (cached == null) {
        return null;
      }
      return CachedNotifications(
        items: _parseAll(cached.items),
        cachedAt: cached.cachedAt,
      );
    } catch (_) {
      return null;
    }
  }

  @override
  Future<Result<NotificationsPageData>> getPage(int page) {
    return guardResult(() async {
      final json = await _remote.fetchPage(page);
      if (page == 1) {
        await _quietly(() => _local.save(json.items));
      }
      return NotificationsPageData(
        items: _parseAll(json.items),
        hasNext: json.hasNext,
      );
    });
  }

  @override
  Future<Result<void>> markRead(String id) {
    return guardResult(() async {
      await _remote.markRead(id);
      await _quietly(() => _local.markRead(id));
    });
  }

  @override
  Future<Result<void>> markAllRead() {
    return guardResult(() async {
      await _remote.markAllRead();
      await _quietly(() => _local.markRead(null));
    });
  }

  @override
  Future<Result<int>> getUnreadCount() {
    return guardResult(_remote.fetchUnreadCount);
  }

  static List<AppNotification> _parseAll(List<Json> items) {
    return [
      for (final item in items)
        if (parseNotification(item) case final notification?) notification,
    ];
  }

  /// فشل الكتابة في الكاش لا يجب أن يفشل العملية الأصلية.
  static Future<void> _quietly(Future<void> Function() action) async {
    try {
      await action();
    } catch (_) {}
  }
}
