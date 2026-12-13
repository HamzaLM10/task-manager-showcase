import 'package:flutter/material.dart';
import 'package:task_manager/core/widgets/hamzaApp_mark.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/hamza_app_mark.dart';
import '../../../../l10n/app_localizations.dart';

class HomeHeader extends StatelessWidget {
  const HomeHeader({
    super.key,
    required this.name,
    required this.unreadCount,
    required this.onNotificationsPressed,
    this.avatarUrl,
  });

  final String name;
  final String? avatarUrl;
  final int unreadCount;
  final VoidCallback onNotificationsPressed;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = context.colors;
    final textTheme = Theme.of(context).textTheme;
    final firstName = _firstName(name);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Stack(
          alignment: Alignment.center,
          children: [
            Row(
              children: [
                _Avatar(name: name, url: avatarUrl),
                const Spacer(),
                _BellButton(
                  count: unreadCount,
                  tooltip: l10n.notifications,
                  onPressed: onNotificationsPressed,
                ),
              ],
            ),
            const hamza_appLogo(height: 48),
          ],
        ),
        const SizedBox(height: 18),
        Text(
          l10n.homeGreeting(firstName),
          style: textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.w700,
            color: colors.primaryText,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          l10n.homeGreetingSubtitle,
          style: textTheme.bodyMedium?.copyWith(color: colors.secondaryText),
        ),
      ],
    );
  }

  static String _firstName(String fullName) {
    final trimmed = fullName.trim();
    if (trimmed.isEmpty) {
      return '';
    }
    return trimmed.split(RegExp(r'\s+')).first;
  }
}

class _Avatar extends StatelessWidget {
  const _Avatar({required this.name, required this.url});

  final String name;
  final String? url;

  static const double _size = 48;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final fallback = Container(
      width: _size,
      height: _size,
      alignment: Alignment.center,
      color: colors.surfaceElevated,
      child: Text(
        _initial(name),
        style: Theme.of(context).textTheme.titleMedium?.copyWith(
              color: colors.primaryText,
              fontWeight: FontWeight.w700,
            ),
      ),
    );

    final imageUrl = url;
    return Container(
      padding: const EdgeInsets.all(2),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: colors.accent, width: 1.5),
      ),
      child: ClipOval(
        child: imageUrl == null || imageUrl.isEmpty
            ? fallback
            : Image.network(
                imageUrl,
                width: _size,
                height: _size,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) => fallback,
                loadingBuilder: (context, child, progress) {
                  return progress == null ? child : fallback;
                },
              ),
      ),
    );
  }

  static String _initial(String fullName) {
    final trimmed = fullName.trim();
    if (trimmed.isEmpty) {
      return '?';
    }
    return String.fromCharCode(trimmed.runes.first).toUpperCase();
  }
}

class _BellButton extends StatelessWidget {
  const _BellButton({
    required this.count,
    required this.tooltip,
    required this.onPressed,
  });

  final int count;
  final String tooltip;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Tooltip(
      message: tooltip,
      child: Material(
        color: colors.surface,
        shape: CircleBorder(side: BorderSide(color: colors.border)),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: onPressed,
          child: SizedBox(
            width: 46,
            height: 46,
            child: Center(
              child: Badge(
                isLabelVisible: count > 0,
                backgroundColor: colors.danger,
                textColor: Colors.white,
                label: Text(count > 99 ? '99+' : '$count'),
                child: Icon(
                  Icons.notifications_none_rounded,
                  color: colors.primaryText,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
