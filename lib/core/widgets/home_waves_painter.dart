import 'package:flutter/material.dart';

/// موجات ناعمة خلف ترويسة الصفحة الرئيسية (مستوحاة من التصميم).
/// التصميم المرجعي RTL، لذلك تُقلب الموجات أفقياً في LTR عبر [mirror].
class HomeWavesPainter extends CustomPainter {
  const HomeWavesPainter({
    required this.primaryColor,
    required this.secondaryColor,
    required this.mirror,
  });

  final Color primaryColor;
  final Color secondaryColor;
  final bool mirror;

  @override
  void paint(Canvas canvas, Size size) {
    if (mirror) {
      canvas.translate(size.width, 0);
      canvas.scale(-1, 1);
    }

    final w = size.width;
    final h = size.height;

    final back = Path()
      ..moveTo(0, 0)
      ..lineTo(0, h * 0.62)
      ..cubicTo(w * 0.18, h * 0.38, w * 0.38, h * 0.30, w * 0.60, h * 0.46)
      ..cubicTo(w * 0.80, h * 0.60, w * 0.92, h * 0.52, w, h * 0.34)
      ..lineTo(w, 0)
      ..close();
    canvas.drawPath(back, Paint()..color = secondaryColor);

    final front = Path()
      ..moveTo(0, 0)
      ..lineTo(0, h * 0.40)
      ..cubicTo(w * 0.22, h * 0.58, w * 0.42, h * 0.50, w * 0.64, h * 0.30)
      ..cubicTo(w * 0.80, h * 0.16, w * 0.92, h * 0.18, w, h * 0.10)
      ..lineTo(w, 0)
      ..close();
    canvas.drawPath(front, Paint()..color = primaryColor);
  }

  @override
  bool shouldRepaint(HomeWavesPainter oldDelegate) {
    return oldDelegate.primaryColor != primaryColor ||
        oldDelegate.secondaryColor != secondaryColor ||
        oldDelegate.mirror != mirror;
  }
}
