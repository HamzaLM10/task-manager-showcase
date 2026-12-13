import 'dart:async';
import 'dart:developer' as developer;

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';

import '../network/api_client.dart';
import 'push_token_provider.dart';

/// إشعار وصل من FCM، بعد تحويله إلى نوع بسيط لا يعتمد على Firebase.
class PushMessage {
  const PushMessage({this.title, this.body, this.data = const {}});

  final String? title;
  final String? body;
  final Map<String, dynamic> data;

  factory PushMessage.fromRemote(RemoteMessage message) {
    return PushMessage(
      title: message.notification?.title,
      body: message.notification?.body,
      data: Map<String, dynamic>.from(message.data),
    );
  }
}

/// كل ما يخص إشعارات الهاتف (FCM) في مكان واحد:
/// - init(): تهيئة Firebase مرة واحدة عند بدء التطبيق (تفشل بصمت إن لم يُضبط
///   Firebase بعد، فيعمل التطبيق بلا push).
/// - enableForUser(): بعد تسجيل الدخول: طلب الإذن، جلب token، تسجيله في
///   السيرفر (POST /push-devices)، ومتابعة تجدّد الـ token.
/// - disableForUser(): بعد الخروج: حذف token الجهاز فلا تصله إشعارات الحساب
///   السابق.
/// - [foreground] إشعار وصل والتطبيق مفتوح (النظام لا يعرضه تلقائياً).
/// - [opened] المستخدم ضغط إشعاراً من شريط النظام.
class PushService implements PushTokenProvider {
  PushService(this._api);

  final ApiClient _api;

  /// الـ API يقبل حالياً القيمة web فقط (StorePushDeviceRequest.platform).
  /// عندما يضيف مطوّر الـ back end android و ios نغيّرها حسب النظام.
  static const String registrationPlatform = 'web';

  final StreamController<PushMessage> _foreground =
      StreamController<PushMessage>.broadcast();
  final StreamController<PushMessage> _opened =
      StreamController<PushMessage>.broadcast();

  bool _ready = false;
  bool _listening = false;
  String? _registeredToken;
  StreamSubscription<String>? _tokenRefreshSub;

  Stream<PushMessage> get foreground => _foreground.stream;
  Stream<PushMessage> get opened => _opened.stream;

  bool get isReady => _ready;

  Future<void> init() async {
    if (_ready) {
      return;
    }
    try {
      // على Android تقرأ الإعدادات من google-services.json تلقائياً.
      await Firebase.initializeApp();
      _ready = true;
    } catch (error, stackTrace) {
      developer.log(
        'Firebase غير مضبوط: إشعارات الهاتف معطّلة',
        error: error,
        stackTrace: stackTrace,
      );
      return;
    }

    if (!_listening) {
      _listening = true;
      FirebaseMessaging.onMessage.listen(
        (message) => _foreground.add(PushMessage.fromRemote(message)),
      );
      FirebaseMessaging.onMessageOpenedApp.listen(
        (message) => _opened.add(PushMessage.fromRemote(message)),
      );
    }
  }

  /// الإشعار الذي فتح التطبيق وهو مغلق تماماً (cold start)، إن وُجد.
  Future<PushMessage?> takeInitialMessage() async {
    if (!_ready) {
      return null;
    }
    try {
      final message = await FirebaseMessaging.instance.getInitialMessage();
      return message == null ? null : PushMessage.fromRemote(message);
    } catch (_) {
      return null;
    }
  }

  Future<void> enableForUser() async {
    if (!_ready) {
      return;
    }
    try {
      final messaging = FirebaseMessaging.instance;
      // Android 13+ وiOS: يظهر حوار إذن النظام. الرفض لا يمنع التطبيق من العمل.
      await messaging.requestPermission();

      final token = await messaging.getToken();
      if (token != null) {
        await _register(token);
      }
      await _tokenRefreshSub?.cancel();
      _tokenRefreshSub = messaging.onTokenRefresh.listen(_register);
    } catch (error, stackTrace) {
      developer.log(
        'فشل تفعيل الإشعارات',
        error: error,
        stackTrace: stackTrace,
      );
    }
  }

  Future<void> disableForUser() async {
    await _tokenRefreshSub?.cancel();
    _tokenRefreshSub = null;
    _registeredToken = null;
    if (!_ready) {
      return;
    }
    try {
      await FirebaseMessaging.instance.deleteToken();
    } catch (_) {}
  }

  @override
  Future<String?> currentToken() async {
    if (!_ready) {
      return null;
    }
    try {
      return await FirebaseMessaging.instance.getToken();
    } catch (_) {
      return null;
    }
  }

  Future<void> _register(String token) async {
    if (token == _registeredToken) {
      return;
    }
    try {
      await _api.post(
        '/push-devices',
        data: {'token': token, 'platform': registrationPlatform},
      );
      _registeredToken = token;
    } catch (error, stackTrace) {
      // التسجيل بأفضل جهد: يُعاد عند الدخول التالي أو تجدّد الـ token.
      developer.log(
        'فشل تسجيل جهاز الإشعارات',
        error: error,
        stackTrace: stackTrace,
      );
    }
  }
}
