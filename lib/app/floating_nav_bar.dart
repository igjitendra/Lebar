import 'package:flutter/material.dart';
import 'package:lebar_book/app/theme/app_tokens.dart';

class FloatingNavItem {
  const FloatingNavItem({required this.icon, required this.label});

  final IconData icon;
  final String label;
}

class FloatingNavBar extends StatelessWidget {
  const FloatingNavBar({
    super.key,
    required this.items,
    required this.selectedIndex,
    required this.onSelect,
  });

  final List<FloatingNavItem> items;
  final int selectedIndex;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    final scheme = context.colors;
    final dark = Theme.of(context).brightness == Brightness.dark;

    final maxBarWidth = (MediaQuery.sizeOf(context).width - 28).clamp(
      240.0,
      480.0,
    );

    return Container(
      constraints: BoxConstraints(maxWidth: maxBarWidth),
      padding: const EdgeInsets.all(5),
      decoration: BoxDecoration(
        color: dark
            ? const Color(0xFF1E1E22).withValues(alpha: 0.96)
            : Colors.white.withValues(alpha: 0.96),
        borderRadius: BorderRadius.circular(34),
        border: Border.all(
          color: dark
              ? Colors.white.withValues(alpha: 0.08)
              : Colors.black.withValues(alpha: 0.07),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: dark ? 0.42 : 0.12),
            blurRadius: 24,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (var i = 0; i < items.length; i++)
              _NavPill(
                item: items[i],
                selected: i == selectedIndex,
                onTap: () => onSelect(i),
                activeColor: scheme.primary,
                activeFg: scheme.onPrimary,
                inactiveColor: context.tokens.muted,
              ),
          ],
        ),
      ),
    );
  }
}

class _NavPill extends StatelessWidget {
  const _NavPill({
    required this.item,
    required this.selected,
    required this.onTap,
    required this.activeColor,
    required this.activeFg,
    required this.inactiveColor,
  });

  final FloatingNavItem item;
  final bool selected;
  final VoidCallback onTap;
  final Color activeColor;
  final Color activeFg;
  final Color inactiveColor;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOutCubic,
        height: 44,
        padding: EdgeInsets.symmetric(horizontal: selected ? 14 : 11),
        decoration: BoxDecoration(
          color: selected ? activeColor : Colors.transparent,
          borderRadius: BorderRadius.circular(24),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              item.icon,
              size: 19,
              color: selected ? activeFg : inactiveColor,
            ),
            const SizedBox(width: 5),
            Text(
              item.label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
                color: selected ? activeFg : inactiveColor,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
