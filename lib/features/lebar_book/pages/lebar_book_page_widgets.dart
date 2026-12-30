part of 'lebar_book_page.dart';

class _QuickActionChip extends StatelessWidget {
  const _QuickActionChip({
    required this.icon,
    required this.label,
    required this.tint,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final Color tint;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ExpressSquish(
      haptic: true,
      scale: 0.94,
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: tint.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: tint.withValues(alpha: 0.28)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 15.5, color: tint),
            const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w800,
                color: tint,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FilterPill extends StatelessWidget {
  const _FilterPill({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = context.colors;
    return ExpressSquish(
      haptic: true,
      scale: 0.95,
      onTap: onTap,
      child: AnimatedContainer(
        duration: Express.fast,
        padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 7.5),
        decoration: BoxDecoration(
          color: selected
              ? scheme.primary.withValues(alpha: 0.16)
              : scheme.surfaceContainer,
          borderRadius: BorderRadius.circular(99),
          border: Border.all(
            color: selected ? scheme.primary : context.tokens.cardBorder,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w800,
            color: selected ? scheme.primary : context.tokens.muted,
          ),
        ),
      ),
    );
  }
}

class _QuickStatusBtn extends StatelessWidget {
  const _QuickStatusBtn({
    required this.label,
    required this.sublabel,
    required this.color,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final String sublabel;
  final Color color;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ExpressSquish(
      onTap: onTap,
      child: AnimatedContainer(
        duration: Express.fast,
        padding: const EdgeInsets.symmetric(vertical: 11, horizontal: 6),
        decoration: BoxDecoration(
          color: selected
              ? color.withValues(alpha: 0.22)
              : context.colors.surfaceContainerHigh,
          borderRadius: BorderRadius.circular(15),
          border: Border.all(
            color: selected ? color : context.tokens.cardBorder,
            width: selected ? 1.8 : 1,
          ),
        ),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (selected) ...[
                    Icon(LucideIcons.circleCheckBig, size: 16, color: color),
                    const SizedBox(width: 4),
                  ],
                  Text(
                    label,
                    style: TextStyle(
                      fontSize: 14.5,
                      fontWeight: FontWeight.w900,
                      color: color,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 2),
              Text(
                sublabel,
                maxLines: 1,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: selected ? color : context.colors.onSurface,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _EntryLogTile extends StatelessWidget {
  const _EntryLogTile({
    required this.entry,
    required this.breakdown,
    required this.hindi,
    required this.onTap,
  });

  final AttendanceEntry entry;
  final DailyEarningsBreakdown breakdown;
  final bool hindi;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final date = AppDateUtils.parseDayKey(entry.dateKey);
    final weekday = AppDateUtils.weekdayShort(date, hindi: hindi);
    final statusColor = switch (entry.status) {
      AttendanceStatus.present => tokens.present,
      AttendanceStatus.paidHoliday => tokens.holiday,
      AttendanceStatus.halfDay => tokens.halfDay,
      AttendanceStatus.absent => tokens.absent,
    };

    return ExpressCard(
      padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 13),
      haptic: true,
      onTap: onTap,
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: statusColor.withValues(alpha: 0.16),
              borderRadius: BorderRadius.circular(13),
            ),
            child: Text(
              entry.status.shortCode,
              style: TextStyle(
                fontSize: 14.5,
                fontWeight: FontWeight.w900,
                color: statusColor,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${AppDateUtils.formatShortDate(date, hindi: hindi)} • $weekday',
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                if (entry.note.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 1),
                    child: Text(
                      entry.note,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontSize: 12, color: tokens.muted),
                    ),
                  ),
                if (entry.otHours > 0 ||
                    entry.advanceAmount > 0 ||
                    entry.photoPaths.isNotEmpty) ...[
                  const SizedBox(height: 5),
                  Wrap(
                    spacing: 5,
                    runSpacing: 4,
                    children: [
                      if (entry.otHours > 0)
                        _MiniBadge(
                          text:
                              '+${AppFormatters.formatHours(entry.otHours)} OT',
                          color: tokens.proof,
                        ),
                      if (entry.advanceAmount > 0)
                        _MiniBadge(
                          text:
                              '-${AppFormatters.formatInr(entry.advanceAmount)}',
                          color: tokens.halfDay,
                        ),
                      if (entry.photoPaths.isNotEmpty)
                        _MiniBadge(
                          text: '📷 ${entry.photoPaths.length}',
                          color: tokens.proof,
                        ),
                    ],
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(width: 8),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                AppFormatters.formatInr(breakdown.grossEarnings),
                style: TextStyle(
                  fontSize: 14.5,
                  fontWeight: FontWeight.w900,
                  color: breakdown.grossEarnings > 0
                      ? statusColor
                      : tokens.muted,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
              if (entry.otHours > 0)
                Text(
                  'OT ${AppFormatters.formatInr(breakdown.otPay)}',
                  style: TextStyle(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w700,
                    color: tokens.proof,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _MiniBadge extends StatelessWidget {
  const _MiniBadge({required this.text, required this.color});

  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2.5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(7),
      ),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w800,
          color: color,
        ),
      ),
    );
  }
}
