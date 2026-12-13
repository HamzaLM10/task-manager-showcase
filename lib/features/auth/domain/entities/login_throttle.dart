import 'dart:math' as math;

/// سياسة قفل محاولات الدخول بعد كلمة مرور خاطئة.
///
/// خمس محاولات فاشلة تفتح القفل الأول، ثم تتضاعف المدة تصاعدياً:
/// دقيقة → 5 دقائق → 15 دقيقة → 30 دقيقة → ساعة (الحد الأعلى).
/// بعد انتهاء أي قفل يعود للمستخدم خمس محاولات جديدة، لكن القفل التالي يكون
/// أطول؛ وهذا هو النمط الموصى به (progressive lockout) لأنه يحمي من التخمين
/// دون معاقبة من أخطأ مرة أو مرتين. النجاح أو إعادة تعيين كلمة المرور يصفّر
/// السجل كله.
class LoginThrottle {
  const LoginThrottle({
    this.failures = 0,
    this.strikes = 0,
    this.lockedUntil,
    this.updatedAt,
  });

  /// عدد المحاولات قبل أول قفل.
  static const int maxAttempts = 5;

  /// مدد الأقفال المتتالية. آخر عنصر يتكرر بعد استنفاد القائمة.
  static const List<Duration> lockDurations = [
    Duration(minutes: 1),
    Duration(minutes: 5),
    Duration(minutes: 15),
    Duration(minutes: 30),
    Duration(hours: 1),
  ];

  /// بعد يوم بلا محاولات تُنسى الأقفال القديمة حتى لا يبقى الحساب متصاعداً
  /// إلى الأبد بسبب أخطاء قديمة.
  static const Duration staleAfter = Duration(hours: 24);

  /// المحاولات الفاشلة في النافذة الحالية (أقل من maxAttempts).
  final int failures;

  /// عدد مرات بلوغ القفل، وهو الذي يحدد مدة القفل التالي.
  final int strikes;

  final DateTime? lockedUntil;
  final DateTime? updatedAt;

  bool isLockedAt(DateTime now) => lockedUntil?.isAfter(now) ?? false;

  Duration remainingAt(DateTime now) {
    final until = lockedUntil;
    if (until == null) {
      return Duration.zero;
    }
    final remaining = until.difference(now);
    return remaining.isNegative ? Duration.zero : remaining;
  }

  int get attemptsLeft => math.max(0, maxAttempts - failures);

  bool isStaleAt(DateTime now) {
    final updated = updatedAt;
    return updated == null || now.difference(updated) > staleAfter;
  }

  /// يسجل محاولة فاشلة. عند بلوغ الحد يبدأ قفل جديد بمدة أطول.
  LoginThrottle registerFailure(DateTime now) {
    final attempts = failures + 1;
    if (attempts < maxAttempts) {
      return LoginThrottle(
        failures: attempts,
        strikes: strikes,
        lockedUntil: lockedUntil,
        updatedAt: now,
      );
    }
    final nextStrike = strikes + 1;
    return LoginThrottle(
      failures: 0,
      strikes: nextStrike,
      lockedUntil: now.add(durationForStrike(nextStrike)),
      updatedAt: now,
    );
  }

  /// يفرض قفلاً بمدة يحددها السيرفر (429) دون الانتظار لخمس محاولات.
  LoginThrottle lockFor(DateTime now, Duration duration) {
    return LoginThrottle(
      failures: 0,
      strikes: math.max(strikes, 1),
      lockedUntil: now.add(duration),
      updatedAt: now,
    );
  }

  static Duration durationForStrike(int strike) {
    final index = (strike - 1).clamp(0, lockDurations.length - 1);
    return lockDurations[index];
  }

  /// مفتاح التخزين: البريد أو الهاتف بعد توحيد شكله.
  /// الهاتف يُقارن بلا مسافات أو شرطات، والبريد بلا حساسية لحالة الأحرف.
  static String normalizeIdentifier(String identifier) {
    final value = identifier.trim().toLowerCase();
    if (value.contains('@')) {
      return value;
    }
    return value.replaceAll(RegExp(r'[\s\-]'), '');
  }

  Map<String, dynamic> toJson() {
    return {
      'failures': failures,
      'strikes': strikes,
      'locked_until': lockedUntil?.toIso8601String(),
      'updated_at': updatedAt?.toIso8601String(),
    };
  }

  factory LoginThrottle.fromJson(Map<String, dynamic> json) {
    return LoginThrottle(
      failures: json['failures'] as int? ?? 0,
      strikes: json['strikes'] as int? ?? 0,
      lockedUntil: DateTime.tryParse(json['locked_until'] as String? ?? ''),
      updatedAt: DateTime.tryParse(json['updated_at'] as String? ?? ''),
    );
  }
}
