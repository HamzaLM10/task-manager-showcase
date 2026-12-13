import 'package:equatable/equatable.dart';

/// نوع الإشعار كما نفهمه من حقل type في الـ API (الـ spec لا يوثّق القيم،
/// فيُستنتج النوع من نص الـ type وأي كلمة معروفة فيه).
enum NotificationKind {
  taskCompleted,
  taskAssigned,
  taskCreated,
  taskUpdated,
  taskDeleted,
  projectCreated,
  projectUpdated,
  projectDeleted,
  comment,
  member,
  ticket,
  announcement,
  workReport,
  generic,
}

enum NotificationFilter { all, unread, read }

/// الاسم AppNotification لأن Flutter يعرّف Notification بمعنى آخر.
class AppNotification extends Equatable {
  const AppNotification({
    required this.id,
    required this.type,
    required this.kind,
    this.title,
    this.message,
    this.readAt,
    this.createdAt,
    this.taskId,
    this.projectId,
    this.ticketId,
  });

  final String id;

  /// نص type الخام من السيرفر (للتشخيص).
  final String type;
  final NotificationKind kind;

  /// عنوان من السيرفر إن وُجد (عربي فقط). العنوان المعروض يأتي من l10n حسب
  /// [kind]، وهذا يُستعمل فقط للنوع generic.
  final String? title;
  final String? message;
  final DateTime? readAt;
  final DateTime? createdAt;

  /// الهدف الذي يفتحه الضغط، إن عرفنا رقمه من data.
  final int? taskId;
  final int? projectId;

  /// رقم طلب الموظف في إشعارات الطلبات (قد لا يوجد في data).
  final int? ticketId;

  bool get isRead => readAt != null;

  bool get hasTarget =>
      taskId != null || projectId != null || kind == NotificationKind.ticket;

  AppNotification markedRead(DateTime at) {
    return AppNotification(
      id: id,
      type: type,
      kind: kind,
      title: title,
      message: message,
      readAt: readAt ?? at,
      createdAt: createdAt,
      taskId: taskId,
      projectId: projectId,
      ticketId: ticketId,
    );
  }

  AppNotification markedUnread() {
    return AppNotification(
      id: id,
      type: type,
      kind: kind,
      title: title,
      message: message,
      readAt: null,
      createdAt: createdAt,
      taskId: taskId,
      projectId: projectId,
      ticketId: ticketId,
    );
  }

  @override
  List<Object?> get props => [
        id,
        type,
        kind,
        title,
        message,
        readAt,
        createdAt,
        taskId,
        projectId,
        ticketId,
      ];
}

class NotificationsPageData extends Equatable {
  const NotificationsPageData({required this.items, required this.hasNext});

  final List<AppNotification> items;
  final bool hasNext;

  @override
  List<Object?> get props => [items, hasNext];
}

class CachedNotifications extends Equatable {
  const CachedNotifications({required this.items, required this.cachedAt});

  final List<AppNotification> items;
  final DateTime cachedAt;

  @override
  List<Object?> get props => [items, cachedAt];
}
