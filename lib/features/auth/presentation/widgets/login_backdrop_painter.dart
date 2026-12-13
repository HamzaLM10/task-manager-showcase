import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';

/// خلفية شاشة Login: موجات وأقواس ذهبية. تُرسم على طبقتين حول صورة المبنى:
/// [foreground] false = التوهج والأقواس (تحت الصورة)،
/// و true = "الورقة" الموجية التي تحمل الحقول والموجات السفلية (فوق الصورة).
/// كل الألوان مشتقة من AppColorTokens.
class LoginBackdropPainter extends CustomPainter {
  const LoginBackdropPainter({
    required this.colors,
    required this.isDark,
    required this.isRtl,
    required this.foreground,
  });

  final AppColorTokens colors;
  final bool isDark;
  final bool isRtl;
  final bool foreground;

  @override
  void paint(Canvas canvas, Size size) {
    if (isRtl) {
      canvas.translate(size.width, 0);
      canvas.scale(-1, 1);
    }
    if (foreground) {
      _paintSheet(canvas, size);
      _paintBottomWaves(canvas, size);
    } else {
      _paintTopDecor(canvas, size);
    }
  }

  void _paintTopDecor(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final glowRect = Rect.fromCircle(
      center: Offset(w * 0.85, h * 0.14),
      radius: w * 0.95,
    );
    canvas.drawRect(
      glowRect,
      Paint()
        ..shader = RadialGradient(
          colors: [
            colors.accent.withValues(alpha: isDark ? 0.30 : 0.40),
            colors.accent.withValues(alpha: 0),
          ],
        ).createShader(glowRect),
    );

    final bigArc = Rect.fromCenter(
      center: Offset(w * 0.92, h * 0.02),
      width: w * 1.1,
      height: h * 0.42,
    );
    canvas.drawOval(
      bigArc,
      Paint()..color = colors.accent.withValues(alpha: isDark ? 0.10 : 0.14),
    );
    canvas.drawOval(
      bigArc,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2
        ..color = colors.accent.withValues(alpha: isDark ? 0.28 : 0.45),
    );

    final smallArc = Rect.fromCenter(
      center: Offset(w * 1.05, 0),
      width: w * 0.95,
      height: h * 0.30,
    );
    canvas.drawOval(
      smallArc,
      Paint()..color = colors.accent.withValues(alpha: isDark ? 0.08 : 0.12),
    );
  }

  Path _crest(double w, double h, {double dy = 0}) {
    return Path()
      ..moveTo(0, h * 0.375 + dy)
      ..cubicTo(w * 0.22, h * 0.375 + dy, w * 0.32, h * 0.435 + dy,
          w * 0.55, h * 0.43 + dy)
      ..cubicTo(w * 0.78, h * 0.425 + dy, w * 0.88, h * 0.405 + dy, w,
          h * 0.40 + dy);
  }

  void _paintSheet(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final sheet = _crest(w, h)
      ..lineTo(w, h)
      ..lineTo(0, h)
      ..close();
    canvas.drawPath(sheet, Paint()..color = colors.background);

    final crestRect = Rect.fromLTWH(0, 0, w, h);
    canvas.drawPath(
      _crest(w, h),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3
        ..shader = LinearGradient(
          colors: [
            colors.accent.withValues(alpha: 0.15),
            colors.accent.withValues(alpha: 0.95),
            colors.accent.withValues(alpha: 0.35),
          ],
          stops: const [0, 0.55, 1],
        ).createShader(crestRect),
    );
    canvas.drawPath(
      _crest(w, h, dy: -h * 0.018),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.4
        ..color = colors.accent.withValues(alpha: isDark ? 0.30 : 0.45),
    );
  }

  void _paintBottomWaves(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final back = Path()
      ..moveTo(0, h * 0.90)
      ..cubicTo(w * 0.28, h * 0.84, w * 0.55, h * 0.98, w, h * 0.87);
    final backFill = Path.from(back)
      ..lineTo(w, h)
      ..lineTo(0, h)
      ..close();
    final backRect = Rect.fromLTWH(0, h * 0.82, w, h * 0.18);
    canvas.drawPath(
      backFill,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            colors.accent.withValues(alpha: isDark ? 0.30 : 0.38),
            colors.accent.withValues(alpha: 0.05),
          ],
        ).createShader(backRect),
    );
    canvas.drawPath(
      back,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6
        ..color = colors.accent.withValues(alpha: isDark ? 0.75 : 0.85),
    );

    final front = Path()
      ..moveTo(0, h * 0.95)
      ..cubicTo(w * 0.30, h * 0.90, w * 0.62, h * 1.0, w, h * 0.93);
    final frontFill = Path.from(front)
      ..lineTo(w, h)
      ..lineTo(0, h)
      ..close();
    final frontRect = Rect.fromLTWH(0, h * 0.90, w, h * 0.10);
    final top = isDark
        ? colors.surface
        : Color.lerp(colors.primaryText, colors.primary, 0.35)!;
    final bottom = isDark ? colors.backgroundSecondary : colors.primaryText;
    canvas.drawPath(
      frontFill,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [top, bottom],
        ).createShader(frontRect),
    );
    canvas.drawPath(
      front,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2
        ..color = colors.accent.withValues(alpha: isDark ? 0.55 : 0.60),
    );
  }

  @override
  bool shouldRepaint(covariant LoginBackdropPainter oldDelegate) {
    return oldDelegate.colors != colors ||
        oldDelegate.isDark != isDark ||
        oldDelegate.isRtl != isRtl ||
        oldDelegate.foreground != foreground;
  }
}
