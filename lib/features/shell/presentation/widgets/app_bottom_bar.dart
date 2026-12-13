import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../l10n/app_localizations.dart';

/// وجهات الشريط السفلي. الترتيب هنا هو ترتيب الفروع (branches) في الـ router.
enum AppTab { home, projects, tasks, more }

/// شريط تنقل سفلي بتجويف دائري لزر الإضافة المرتفع (من التصميم المرجعي).
/// الترتيب الداخلي منطقي (start إلى end) فيتبدل تلقائياً مع RTL.
class AppBottomBar extends StatelessWidget {
  const AppBottomBar({
    super.key,
    required this.currentIndex,
    required this.onSelected,
    required this.showAdd,
    required this.onAdd,
  });

  final int currentIndex;
  final ValueChanged<int> onSelected;

  /// false عندما تكون allows_writes معطلة: يختفي الزر والتجويف.
  final bool showAdd;
  final VoidCallback onAdd;

  static const double _barHeight = 66;
  static const double _rise = 30;
  static const double _addSize = 58;
  static const double _gap = 84;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = context.colors;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final items = <_NavItem>[
      _NavItem(
        tab: AppTab.home,
        icon: Icons.home_outlined,
        activeIcon: Icons.home_rounded,
        label: l10n.navHome,
      ),
      _NavItem(
        tab: AppTab.projects,
        icon: Icons.folder_outlined,
        activeIcon: Icons.folder_rounded,
        label: l10n.navProjects,
      ),
      _NavItem(
        tab: AppTab.tasks,
        icon: Icons.check_box_outlined,
        activeIcon: Icons.check_box_rounded,
        label: l10n.navTasks,
      ),
      _NavItem(
        tab: AppTab.more,
        icon: Icons.grid_view_outlined,
        activeIcon: Icons.grid_view_rounded,
        label: l10n.navMore,
      ),
    ];

    Widget buildItem(_NavItem item) {
      return Expanded(
        child: _BarButton(
          item: item,
          selected: currentIndex == item.tab.index,
          onTap: () => onSelected(item.tab.index),
        ),
      );
    }

    final rowChildren = <Widget>[
      buildItem(items[0]),
      buildItem(items[1]),
      if (showAdd) const SizedBox(width: _gap),
      buildItem(items[2]),
      buildItem(items[3]),
    ];

    return SafeArea(
      top: false,
      child: SizedBox(
        height: _barHeight + _rise,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              height: _barHeight,
              child: CustomPaint(
                painter: _BarPainter(
                  fill: colors.surface,
                  border: colors.border,
                  shadow: isDark ? Colors.black : colors.primary,
                  notch: showAdd,
                  notchCenterY: 0,
                  notchRadius: _addSize / 2 + 8,
                ),
                child: Row(children: rowChildren),
              ),
            ),
            if (showAdd)
              Positioned(
                top: 0,
                left: 0,
                right: 0,
                child: Center(
                  child: _AddButton(
                    size: _addSize,
                    label: l10n.quickAddTitle,
                    onPressed: onAdd,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _NavItem {
  const _NavItem({
    required this.tab,
    required this.icon,
    required this.activeIcon,
    required this.label,
  });

  final AppTab tab;
  final IconData icon;
  final IconData activeIcon;
  final String label;
}

class _BarButton extends StatelessWidget {
  const _BarButton({
    required this.item,
    required this.selected,
    required this.onTap,
  });

  final _NavItem item;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final color = selected ? colors.primary : colors.secondaryText;

    return Semantics(
      button: true,
      selected: selected,
      label: item.label,
      excludeSemantics: true,
      child: InkResponse(
        onTap: onTap,
        radius: 36,
        child: Padding(
          padding: const EdgeInsets.only(top: 6),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(selected ? item.activeIcon : item.icon, color: color),
              const SizedBox(height: 3),
              Text(
                item.label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                  color: color,
                ),
              ),
              const SizedBox(height: 4),
              AnimatedContainer(
                duration: const Duration(milliseconds: 220),
                width: selected ? 22 : 0,
                height: 3,
                decoration: BoxDecoration(
                  color: colors.accent,
                  borderRadius: BorderRadius.circular(3),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AddButton extends StatelessWidget {
  const _AddButton({
    required this.size,
    required this.label,
    required this.onPressed,
  });

  final double size;
  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final base = isDark ? colors.accent : colors.primary;
    final light = _shift(base, 0.08);
    final dark = _shift(base, -0.08);

    return Semantics(
      button: true,
      label: label,
      excludeSemantics: true,
      child: GestureDetector(
        onTap: onPressed,
        child: Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [light, dark],
            ),
            border: Border.all(
              color: colors.accent.withValues(alpha: 0.7),
              width: 2,
            ),
            boxShadow: [
              BoxShadow(
                color: base.withValues(alpha: isDark ? 0.55 : 0.35),
                blurRadius: isDark ? 22 : 14,
                spreadRadius: isDark ? 2 : 0,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Icon(Icons.add_rounded, size: 32, color: colors.onPrimary),
        ),
      ),
    );
  }

  static Color _shift(Color color, double delta) {
    final hsl = HSLColor.fromColor(color);
    return hsl
        .withLightness((hsl.lightness + delta).clamp(0.0, 1.0).toDouble())
        .toColor();
  }
}

class _BarPainter extends CustomPainter {
  const _BarPainter({
    required this.fill,
    required this.border,
    required this.shadow,
    required this.notch,
    required this.notchCenterY,
    required this.notchRadius,
  });

  final Color fill;
  final Color border;
  final Color shadow;
  final bool notch;
  final double notchCenterY;
  final double notchRadius;

  @override
  void paint(Canvas canvas, Size size) {
    final bar = Path()
      ..addRRect(
        RRect.fromRectAndCorners(
          Offset.zero & size,
          topLeft: const Radius.circular(26),
          topRight: const Radius.circular(26),
        ),
      );

    var shape = bar;
    if (notch) {
      final hole = Path()
        ..addOval(
          Rect.fromCircle(
            center: Offset(size.width / 2, notchCenterY),
            radius: notchRadius,
          ),
        );
      shape = Path.combine(PathOperation.difference, bar, hole);
    }

    canvas.drawShadow(shape, shadow.withValues(alpha: 0.45), 10, false);
    canvas.drawPath(shape, Paint()..color = fill);
    canvas.drawPath(
      shape,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1
        ..color = border,
    );
  }

  @override
  bool shouldRepaint(_BarPainter oldDelegate) {
    return oldDelegate.fill != fill ||
        oldDelegate.border != border ||
        oldDelegate.shadow != shadow ||
        oldDelegate.notch != notch ||
        oldDelegate.notchCenterY != notchCenterY ||
        oldDelegate.notchRadius != notchRadius;
  }
}
