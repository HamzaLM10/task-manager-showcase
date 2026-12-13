import 'package:equatable/equatable.dart';

/// قناة استلام رمز الاستعادة كما يعيدها السيرفر.
enum RecoveryChannel {
  email,
  whatsapp,
  other;

  static RecoveryChannel fromApi(String? value) {
    return switch (value) {
      'email' => RecoveryChannel.email,
      'whatsapp' => RecoveryChannel.whatsapp,
      _ => RecoveryChannel.other,
    };
  }
}

/// جهة اتصال موثّقة يمكن إرسال الرمز إليها. [masked] قناع من السيرفر
/// (مثل a***@mail.com) حتى لا يكشف الـ API العنوان كاملاً قبل التحقق.
class RecoveryOption extends Equatable {
  const RecoveryOption({
    required this.id,
    required this.channel,
    required this.masked,
  });

  final String id;
  final RecoveryChannel channel;
  final String masked;

  @override
  List<Object?> get props => [id, channel, masked];
}

/// نتيجة طلب خيارات الاستعادة: token يُستهلك مرة واحدة عند اختيار جهة،
/// ومعه قائمة الجهات المتاحة.
class RecoveryOptions extends Equatable {
  const RecoveryOptions({
    required this.token,
    required this.options,
    required this.expiresAt,
  });

  final String token;
  final List<RecoveryOption> options;
  final DateTime expiresAt;

  @override
  List<Object?> get props => [token, options, expiresAt];
}
