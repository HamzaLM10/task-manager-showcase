import 'dart:math' as math;

import 'package:flutter/material.dart';

/// الوضع الأفقي على الهاتف: ارتفاع الشاشة قصير ولا يتسع لترويسة طويلة فوق
/// القائمة. نعتمد الارتفاع لا الاتجاه حتى تبقى الأجهزة اللوحية على التخطيط
/// العادي.
bool isCompactHeight(BuildContext context) {
  final size = MediaQuery.sizeOf(context);
  return size.width > size.height && size.height < 520;
}

/// يرتّب ترويسة الصفحة وجسمها:
/// - عمودياً (الافتراضي): الترويسة فوق والجسم يملأ الباقي.
/// - أفقياً على الهاتف: الترويسة في عمود جانبي قابل للتمرير، والجسم يأخذ
///   كامل الارتفاع بجواره، فلا تضيق القائمة إلى سطر واحد.
///
/// عناصر [header] نفسها التي كانت داخل Column، فلا يتغير شكلها.
class AdaptiveHeaderBody extends StatelessWidget {
  const AdaptiveHeaderBody({
    super.key,
    required this.header,
    required this.body,
  });

  final List<Widget> header;
  final Widget body;

  @override
  Widget build(BuildContext context) {
    if (!isCompactHeight(context)) {
      return Column(
        children: [
          ...header,
          Expanded(child: body),
        ],
      );
    }

    final width = MediaQuery.sizeOf(context).width;
    final paneWidth = math.min(400.0, math.max(300.0, width * 0.38));

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: paneWidth,
          child: SingleChildScrollView(
            padding: const EdgeInsets.only(bottom: 16),
            child: Column(children: header),
          ),
        ),
        Expanded(child: body),
      ],
    );
  }
}
