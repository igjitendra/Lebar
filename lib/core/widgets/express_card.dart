import 'package:flutter/material.dart';
import 'package:lebar_book/app/theme/app_tokens.dart';
import 'package:lebar_book/core/motion/express_motion.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

class ExpressCard extends StatelessWidget {
  const ExpressCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.radius = Express.cardRadius,
    this.color,
    this.borderColor,
    this.onTap,
    this.haptic = false,
  });

  final Widget child;
  final EdgeInsets padding;
  final double radius;
  final Color? color;
  final Color? borderColor;
  final VoidCallback? onTap;
  final bool haptic;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final effectiveRadius =
        ExpressSlot.maybeOf(context) ?? BorderRadius.circular(radius);

    final box = Material(
      color: color ?? context.colors.surfaceContainer,
      shape: RoundedRectangleBorder(
        borderRadius: effectiveRadius,
        side: BorderSide(color: borderColor ?? tokens.cardBorder),
      ),
      clipBehavior: Clip.antiAlias,
      child: Padding(padding: padding, child: child),
    );

    if (onTap == null) return box;
    return ExpressSquish(onTap: onTap, haptic: haptic, child: box);
  }
}

class ExpressSlot extends InheritedWidget {
  const ExpressSlot({super.key, required this.radius, required super.child});

  final BorderRadius radius;

  static BorderRadius? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<ExpressSlot>()?.radius;

  @override
  bool updateShouldNotify(ExpressSlot oldWidget) => oldWidget.radius != radius;
}

class ExpressGroup extends StatelessWidget {
  const ExpressGroup({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    const edge = Radius.circular(Express.groupEdge);
    const joint = Radius.circular(Express.groupJoint);
    return Column(
      children: [
        for (var i = 0; i < children.length; i++)
          Padding(
            padding: EdgeInsets.only(
              bottom: i == children.length - 1 ? 0 : Express.groupGap,
            ),
            child: ExpressSlot(
              radius: BorderRadius.only(
                topLeft: i == 0 ? edge : joint,
                topRight: i == 0 ? edge : joint,
                bottomLeft: i == children.length - 1 ? edge : joint,
                bottomRight: i == children.length - 1 ? edge : joint,
              ),
              child: children[i],
            ),
          ),
      ],
    );
  }
}

class ExpressGroupTile extends StatelessWidget {
  const ExpressGroupTile({
    super.key,
    required this.icon,
    required this.title,
    this.subtitle,
    this.tint,
    this.trailing,
    this.busy = false,
    this.onTap,
  });

  final IconData icon;
  final String title;
  final String? subtitle;
  final Color? tint;
  final Widget? trailing;
  final bool busy;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final accent = tint ?? context.colors.primary;
    final tokens = context.tokens;

    return ExpressCard(
      padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 15),
      onTap: busy ? null : onTap,
      haptic: onTap != null,
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: accent.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(13),
            ),
            child: Icon(icon, size: 21, color: accent),
          ),
          const SizedBox(width: 13),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 15.5,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                if (subtitle != null && subtitle!.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 3),
                    child: Text(
                      subtitle!,
                      style: TextStyle(fontSize: 12.5, color: tokens.muted),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          if (busy)
            const SizedBox(
              width: 20,
              height: 20,
              child: CircularProgressIndicator(strokeWidth: 2.2),
            )
          else
            trailing ??
                Icon(LucideIcons.chevronRight, size: 20, color: tokens.muted),
        ],
      ),
    );
  }
}

class MiniStatTile extends StatelessWidget {
  const MiniStatTile({
    super.key,
    required this.icon,
    required this.value,
    required this.label,
    required this.tint,
  });

  final IconData icon;
  final String value;
  final String label;
  final Color tint;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 16, color: tint),
            const SizedBox(width: 5),
            Flexible(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  value,
                  style: TextStyle(
                    fontSize: 17.5,
                    fontWeight: FontWeight.w800,
                    color: context.colors.onSurface,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w700,
            color: context.tokens.muted,
          ),
        ),
      ],
    );
  }
}

class MiniStatRow extends StatelessWidget {
  const MiniStatRow({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final dividerColor = context.tokens.cardBorder;
    return Row(
      children: [
        for (var i = 0; i < children.length; i++) ...[
          if (i > 0)
            Container(
              width: 1,
              height: 28,
              margin: const EdgeInsets.symmetric(horizontal: 6),
              color: dividerColor,
            ),
          Expanded(child: children[i]),
        ],
      ],
    );
  }
}

class AppToast {
  const AppToast._();

  static void show(
    BuildContext context,
    String message, {
    bool isError = false,
  }) {
    final messenger = ScaffoldMessenger.maybeOf(context);
    if (messenger == null) return;
    final keyboardOpen = MediaQuery.viewInsetsOf(context).bottom > 0;
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(
      SnackBar(
        content: Text(
          message,
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        behavior: SnackBarBehavior.floating,
        margin: EdgeInsets.fromLTRB(16, 0, 16, keyboardOpen ? 16 : 84),
        backgroundColor: isError ? context.tokens.absent : null,
        duration: const Duration(seconds: 2),
      ),
    );
  }
}
