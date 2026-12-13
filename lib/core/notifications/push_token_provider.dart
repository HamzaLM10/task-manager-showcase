/// يعطي token الجهاز الحالي للإشعارات (FCM). يعرّفه core ليستعمله الـ auth
/// عند الخروج (حتى يتوقف السيرفر عن إرسال إشعارات هذا المستخدم لهذا الجهاز)
/// دون أن يعرف أي حزمة إشعارات.
abstract interface class PushTokenProvider {
  Future<String?> currentToken();
}
