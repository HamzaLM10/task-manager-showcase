import '../../../../core/error/result.dart';
import '../entities/app_notification.dart';

abstract class NotificationsRepository {
  /// آخر نسخة محفوظة من الصفحة الأولى. لا تفشل أبداً (null عند أي تلف).
  Future<CachedNotifications?> getCached();

  /// صفحة من السيرفر. الصفحة الأولى تُحفظ في الكاش.
  Future<Result<NotificationsPageData>> getPage(int page);

  Future<Result<void>> markRead(String id);

  Future<Result<void>> markAllRead();

  Future<Result<int>> getUnreadCount();
}
