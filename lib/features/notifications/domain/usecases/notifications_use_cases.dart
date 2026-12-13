import '../../../../core/error/result.dart';
import '../entities/app_notification.dart';
import '../repositories/notifications_repository.dart';

class GetCachedNotificationsUseCase {
  const GetCachedNotificationsUseCase(this._repository);

  final NotificationsRepository _repository;

  Future<CachedNotifications?> call() => _repository.getCached();
}

class GetNotificationsPageUseCase {
  const GetNotificationsPageUseCase(this._repository);

  final NotificationsRepository _repository;

  Future<Result<NotificationsPageData>> call(int page) =>
      _repository.getPage(page);
}

class MarkNotificationReadUseCase {
  const MarkNotificationReadUseCase(this._repository);

  final NotificationsRepository _repository;

  Future<Result<void>> call(String id) => _repository.markRead(id);
}

class MarkAllNotificationsReadUseCase {
  const MarkAllNotificationsReadUseCase(this._repository);

  final NotificationsRepository _repository;

  Future<Result<void>> call() => _repository.markAllRead();
}

class GetNotificationsUnreadCountUseCase {
  const GetNotificationsUnreadCountUseCase(this._repository);

  final NotificationsRepository _repository;

  Future<Result<int>> call() => _repository.getUnreadCount();
}
