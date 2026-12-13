import 'dart:async';

import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_dimens.dart';

/// يحوّل المدة المتبقية إلى نص مختصر: mm:ss، أو h:mm:ss عند تجاوز الساعة.
String formatLockoutRemaining(Duration duration) {
  final total = duration.inSeconds;
  final hours = total ~/ 3600;
  final minutes = (total % 3600) ~/ 60;
  final seconds = total % 60;
  String two(int value) => value.toString().padLeft(2, '0');
  return hours > 0
      ? '$hours:${two(minutes)}:${two(seconds)}'
      : '${two(minutes)}:${two(seconds)}';
}

/// شريط تحذيري بعدّاد تنازلي لفترة إيقاف المحاولات. يعيد بناء نفسه كل ثانية
/// وينادي [onExpired] مرة واحدة عندما تنتهي المدة حتى تعيد الشاشة تفعيل الأزرار.
class LockoutCountdown extends StatefulWidget {
  const LockoutCountdown({
    super.key,
    required this.retryAt,
    required this.messageBuilder,
    this.onExpired,
  });

  /// اللحظة التي يُسمح فيها بالمحاولة مجدداً.
  final DateTime retryAt;

  /// يبني النص من المدة المنسقة المتبقية.
  final String Function(String remaining) messageBuilder;

  final VoidCallback? onExpired;

  @override
  State<LockoutCountdown> createState() => _LockoutCountdownState();
}

class _LockoutCountdownState extends State<LockoutCountdown> {
  Timer? _timer;

  Duration get _remaining {
    final value = widget.retryAt.difference(DateTime.now());
    return value.isNegative ? Duration.zero : value;
  }

  @override
  void initState() {
    super.initState();
    _start();
  }

  @override
  void didUpdateWidget(LockoutCountdown oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.retryAt != widget.retryAt) {
      _timer?.cancel();
      _start();
    }
  }

  void _start() {
    if (_remaining <= Duration.zero) {
      return;
    }
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      setState(() {});
      if (_remaining <= Duration.zero) {
        timer.cancel();
        widget.onExpired?.call();
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final remaining = formatLockoutRemaining(_remaining);
    return Semantics(
      liveRegion: true,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: colors.warning.withValues(alpha: 0.14),
          borderRadius: BorderRadius.circular(AppRadius.small),
          border: Border.all(color: colors.warning.withValues(alpha: 0.5)),
        ),
        child: Row(
          children: [
            Icon(Icons.lock_clock_rounded, size: 20, color: colors.warning),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                widget.messageBuilder(remaining),
                style: Theme.of(context).textTheme.bodySmall
                    ?.copyWith(color: colors.primaryText),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
