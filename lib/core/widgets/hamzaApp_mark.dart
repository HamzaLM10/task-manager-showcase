import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

class hamza_appMark extends StatelessWidget {
  const hamza_appMark({super.key, required this.height});

  final double height;

  static const double _aspect = 640 / 532;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return ExcludeSemantics(
      child: SizedBox(
        width: height * _aspect,
        height: height,
        child: Center(
          child: Container(
            width: height,
            height: height,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(height * 0.28),
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [colors.accent, colors.primary],
              ),
            ),
            child: Text(
              'H',
              textScaler: TextScaler.noScaling,
              style: TextStyle(
                color: colors.onPrimary,
                fontSize: height * 0.6,
                fontWeight: FontWeight.w800,
                height: 1,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class hamza_appLogo extends StatelessWidget {
  const hamza_appLogo({super.key, required this.height});

  final double height;

  static const double _aspect = 1300 / 385;

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: SizedBox(
        width: height * _aspect,
        height: height,
        child: FittedBox(
          child: Row(
            textDirection: TextDirection.ltr,
            mainAxisSize: MainAxisSize.min,
            children: [
              const hamza_appMark(height: 48),
              const SizedBox(width: 8),
              Text(
                'Hamza App',
                textDirection: TextDirection.ltr,
                style: TextStyle(
                  color: context.colors.primaryText,
                  fontSize: 30,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}