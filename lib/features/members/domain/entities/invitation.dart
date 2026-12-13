import 'package:equatable/equatable.dart';

import 'position.dart';

enum InvitationChannel {
  email,
  whatsapp;

  static InvitationChannel parse(String? value) =>
      value == 'whatsapp' ? InvitationChannel.whatsapp : InvitationChannel.email;

  String get apiValue => name;
}

enum InvitationStatus {
  pending,
  accepted,
  expired,
  revoked,
  unknown;

  static InvitationStatus parse(String? value) {
    return switch (value) {
      'pending' => InvitationStatus.pending,
      'accepted' => InvitationStatus.accepted,
      'expired' => InvitationStatus.expired,
      'revoked' => InvitationStatus.revoked,
      _ => InvitationStatus.unknown,
    };
  }
}

class Invitation extends Equatable {
  const Invitation({
    required this.id,
    required this.email,
    this.phone = '',
    this.channel = InvitationChannel.email,
    this.assignedRoles = const [],
    this.deliveryFailed = false,
    required this.role,
    required this.status,
    required this.rawStatus,
    this.position,
    this.invitedByName,
    this.expiresAt,
    this.createdAt,
  });

  final int id;
  final String email;
  final String phone;
  final InvitationChannel channel;

  /// أسماء الأدوار المسندة مع الدعوة.
  final List<String> assignedRoles;

  /// true إن تعذّر تسليم رسالة الواتساب (تبقى الدعوة معلّقة).
  final bool deliveryFailed;
  final String role;
  final InvitationStatus status;

  /// النص كما جاء من السيرفر، يُعرض إن كانت الحالة غير معروفة للتطبيق.
  final String rawStatus;
  final PositionRef? position;
  final String? invitedByName;
  final DateTime? expiresAt;
  final DateTime? createdAt;

  bool get isPending => status == InvitationStatus.pending;

  /// الجهة التي أُرسلت إليها الدعوة (بريد أو هاتف حسب القناة).
  String get contact {
    if (channel == InvitationChannel.whatsapp && phone.isNotEmpty) {
      return phone;
    }
    return email.isNotEmpty ? email : phone;
  }

  @override
  List<Object?> get props => [
        id,
        email,
        phone,
        channel,
        assignedRoles,
        deliveryFailed,
        role,
        status,
        rawStatus,
        position,
        invitedByName,
        expiresAt,
        createdAt,
      ];
}
