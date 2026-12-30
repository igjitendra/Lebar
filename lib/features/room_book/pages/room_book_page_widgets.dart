part of 'room_book_page.dart';

class _CategoryFilterPill extends StatelessWidget {
  const _CategoryFilterPill({
    this.icon,
    required this.label,
    required this.selected,
    required this.tint,
    required this.onTap,
  });

  final IconData? icon;
  final String label;
  final bool selected;
  final Color tint;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ExpressSquish(
      haptic: true,
      scale: 0.95,
      onTap: onTap,
      child: AnimatedContainer(
        duration: Express.fast,
        padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 7.5),
        decoration: BoxDecoration(
          color: selected
              ? tint.withValues(alpha: 0.16)
              : context.colors.surfaceContainer,
          borderRadius: BorderRadius.circular(99),
          border: Border.all(
            color: selected ? tint : context.tokens.cardBorder,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[
              Icon(
                icon,
                size: 15.5,
                color: selected ? tint : context.tokens.muted,
              ),
              const SizedBox(width: 6),
            ],
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w800,
                color: selected ? tint : context.tokens.muted,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _GuideStep extends StatelessWidget {
  const _GuideStep({
    required this.icon,
    required this.text,
    required this.color,
  });

  final IconData icon;
  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 16, color: color),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            text,
            style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700),
          ),
        ),
      ],
    );
  }
}

class _ExpenseTile extends StatelessWidget {
  const _ExpenseTile({
    required this.expense,
    required this.icon,
    required this.tint,
    required this.paidByName,
    required this.totalMembers,
    required this.strings,
    required this.onEdit,
    required this.onDelete,
  });

  final RoomExpense expense;
  final IconData icon;
  final Color tint;
  final String paidByName;
  final int totalMembers;
  final AppStrings strings;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final date = AppDateUtils.parseDayKey(expense.dateKey);

    return ExpressCard(
      padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 13),
      haptic: true,
      onTap: onEdit,
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: tint.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(13),
            ),
            child: Icon(icon, size: 21, color: tint),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  expense.itemName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '$paidByName • ${AppDateUtils.formatDayMonth(date, hindi: strings.hindi)} • '
                  '${strings.splitBadge(expense.splitMemberIds.length, totalMembers)}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: 12, color: tokens.muted),
                ),
              ],
            ),
          ),
          if (expense.billPhotoPath.isNotEmpty)
            IconButton(
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => PhotoViewerPage(
                      filePath: expense.billPhotoPath,
                      heroTag: expense.billPhotoPath,
                      title: expense.itemName,
                    ),
                  ),
                );
              },
              icon: Icon(LucideIcons.camera, size: 19, color: tokens.proof),
              visualDensity: VisualDensity.compact,
            ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                AppFormatters.formatInr(expense.amount),
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w900,
                  fontFeatures: [FontFeature.tabularFigures()],
                ),
              ),
              GestureDetector(
                onTap: onDelete,
                child: Padding(
                  padding: const EdgeInsets.only(top: 5, left: 6, bottom: 2),
                  child: Icon(
                    LucideIcons.trash2,
                    size: 17,
                    color: tokens.muted,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
