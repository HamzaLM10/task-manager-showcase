import 'package:equatable/equatable.dart';

enum RegistrationChannel {
  email('email'),
  whatsapp('whatsapp');

  const RegistrationChannel(this.apiValue);

  final String apiValue;
}

enum TeamSizeRange {
  upToFive('1_5'),
  sixToTwenty('6_20'),
  twentyOneToFifty('21_50'),
  fiftyOneToHundred('51_100'),
  overHundred('101_plus');

  const TeamSizeRange(this.apiValue);

  final String apiValue;
}

/// بيانات نموذج التسجيل كما أدخلها المستخدم. تبقى في ذاكرة الـ Bloc فقط
/// (لا تُحفظ على القرص) لأن كلمة المرور تُستعمل لتسجيل الدخول التلقائي بعد التحقق.
class RegistrationDraft extends Equatable {
  const RegistrationDraft({
    required this.channel,
    required this.managerName,
    required this.companyName,
    required this.password,
    required this.teamSize,
    this.companyNameEn,
    this.email,
    this.phone,
  });

  final RegistrationChannel channel;
  final String managerName;
  final String companyName;
  final String? companyNameEn;
  final String? email;
  final String? phone;
  final String password;
  final TeamSizeRange teamSize;

  /// القيمة التي يستعملها LoginUseCase للدخول (بريد أو هاتف).
  String get loginIdentifier =>
      (channel == RegistrationChannel.email ? email : phone) ?? '';

  @override
  List<Object?> get props => [
    channel,
    managerName,
    companyName,
    companyNameEn,
    email,
    phone,
    password,
    teamSize,
  ];
}
