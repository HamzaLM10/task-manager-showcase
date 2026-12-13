import 'package:equatable/equatable.dart';

/// فئة المستلمين كما يعرّفها الـ API (recipient_mode).
enum AnnouncementAudience {
  allEmployees('all_employees'),
  selectedEmployees('selected_employees');

  const AnnouncementAudience(this.apiValue);

  final String apiValue;

  static AnnouncementAudience fromApi(String? value) {
    return value == 'selected_employees'
        ? AnnouncementAudience.selectedEmployees
        : AnnouncementAudience.allEmployees;
  }
}

class Announcement extends Equatable {
  const Announcement({
    required this.id,
    required this.title,
    required this.body,
    required this.audience,
    required this.recipientCount,
    this.createdAt,
    this.updatedAt,
  });

  final int id;
  final String title;
  final String body;
  final AnnouncementAudience audience;
  final int recipientCount;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  @override
  List<Object?> get props => [
        id,
        title,
        body,
        audience,
        recipientCount,
        createdAt,
        updatedAt,
      ];
}

/// مستلم تعميم وحالة قراءته.
class AnnouncementRecipient extends Equatable {
  const AnnouncementRecipient({
    required this.userId,
    required this.name,
    this.avatarUrl,
    this.positionName,
    this.readAt,
  });

  final int userId;
  final String name;
  final String? avatarUrl;
  final String? positionName;
  final DateTime? readAt;

  bool get hasRead => readAt != null;

  @override
  List<Object?> get props => [userId, name, avatarUrl, positionName, readAt];
}

/// ما يُرسل عند نشر تعميم. [employeeIds] تُرسل فقط عند اختيار موظفين محددين.
class AnnouncementDraft extends Equatable {
  const AnnouncementDraft({
    required this.title,
    required this.body,
    required this.audience,
    this.employeeIds = const [],
  });

  final String title;
  final String body;
  final AnnouncementAudience audience;
  final List<int> employeeIds;

  @override
  List<Object?> get props => [title, body, audience, employeeIds];
}
