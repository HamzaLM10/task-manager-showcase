import 'package:equatable/equatable.dart';

/// حالة الطلب كما يعيدها الـ API (TicketRequestStatus). أي قيمة جديدة غير
/// معروفة تصبح [unknown] فلا تظهر لها أزرار قرار.
enum TicketStatus {
  pending('pending'),
  approved('approved'),
  rejected('rejected'),
  inProgress('in_progress'),
  completed('completed'),
  unknown('');

  const TicketStatus(this.apiValue);

  final String apiValue;

  static TicketStatus fromApi(String? value) {
    for (final status in TicketStatus.values) {
      if (status != TicketStatus.unknown && status.apiValue == value) {
        return status;
      }
    }
    return TicketStatus.unknown;
  }
}

/// شخص مرتبط بالطلب (مقدّم الطلب، المراجع، أو مسؤول عن تنفيذه).
class TicketPerson extends Equatable {
  const TicketPerson({
    required this.id,
    required this.name,
    this.avatarUrl,
    this.positionName,
  });

  final int id;
  final String name;
  final String? avatarUrl;
  final String? positionName;

  @override
  List<Object?> get props => [id, name, avatarUrl, positionName];
}

/// موظف أُسند إليه الطلب مع تقدّمه فيه.
class TicketAssignee extends Equatable {
  const TicketAssignee({
    required this.person,
    this.status,
    this.completionNote,
  });

  final TicketPerson person;

  /// حالة الموظف نفسه في تنفيذ الطلب (null إن لم يُرسلها السيرفر).
  final TicketStatus? status;
  final String? completionNote;

  @override
  List<Object?> get props => [person, status, completionNote];
}

class TicketRequest extends Equatable {
  const TicketRequest({
    required this.id,
    required this.title,
    required this.description,
    required this.status,
    this.assignmentNote,
    this.rejectionReason,
    this.reviewedAt,
    this.createdAt,
    this.requester,
    this.reviewer,
    this.assignees = const [],
  });

  final int id;
  final String title;
  final String description;
  final TicketStatus status;
  final String? assignmentNote;
  final String? rejectionReason;
  final DateTime? reviewedAt;
  final DateTime? createdAt;
  final TicketPerson? requester;
  final TicketPerson? reviewer;
  final List<TicketAssignee> assignees;

  bool get isPending => status == TicketStatus.pending;

  /// الإسناد بعد قرار الموافقة فقط: المعلّق لم يُقرَّر فيه بعد، والمرفوض
  /// لا يُسند. (السيرفر هو الحَكَم النهائي.)
  bool get canAssign =>
      status == TicketStatus.approved ||
      status == TicketStatus.inProgress ||
      status == TicketStatus.completed;

  @override
  List<Object?> get props => [
        id,
        title,
        description,
        status,
        assignmentNote,
        rejectionReason,
        reviewedAt,
        createdAt,
        requester,
        reviewer,
        assignees,
      ];
}
