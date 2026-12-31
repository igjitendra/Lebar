import 'package:flutter/material.dart';
import 'package:lebar_book/app/theme/app_tokens.dart';
import 'package:lebar_book/core/motion/express_motion.dart';
import 'package:lebar_book/core/utils/formatters.dart';
import 'package:lebar_book/core/widgets/express_card.dart';
import 'package:lebar_book/features/reports_settings/state/settings_controller.dart';
import 'package:lebar_book/features/tools/data/udhaar_entry.dart';
import 'package:lebar_book/features/tools/state/udhaar_controller.dart';
import 'package:lebar_book/features/tools/widgets/add_udhaar_sheet.dart';
import 'package:lebar_book/features/tools/widgets/person_khata_sheet.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:provider/provider.dart';

enum _UdhaarFilter { all, toGet, toGive, settled }

class UdhaarView extends StatefulWidget {
  const UdhaarView({super.key});

  @override
  State<UdhaarView> createState() => _UdhaarViewState();
}

class _UdhaarViewState extends State<UdhaarView> {
  _UdhaarFilter _filter = _UdhaarFilter.all;
  final _searchCtrl = TextEditingController();

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final strings = context.watch<SettingsController>().strings;
    final udhaarCtrl = context.watch<UdhaarController>();
    final tokens = context.tokens;
    final scheme = context.colors;
    final dark = Theme.of(context).brightness == Brightness.dark;
    final overview = udhaarCtrl.computeOverview();

    final q = _searchCtrl.text.trim().toLowerCase();
    final filtered = overview.people.where((p) {
      if (q.isNotEmpty && !p.displayName.toLowerCase().contains(q)) {
        return false;
      }
      return switch (_filter) {
        _UdhaarFilter.all => true,
        _UdhaarFilter.toGet => p.netBalance > 0.005,
        _UdhaarFilter.toGive => p.netBalance < -0.005,
        _UdhaarFilter.settled => p.netBalance.abs() <= 0.005,
      };
    }).toList();

    final heroSurface = Color.alphaBlend(
      scheme.primary.withValues(alpha: dark ? 0.14 : 0.08),
      scheme.surfaceContainer,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Entrance(
          index: 0,
          child: Container(
            padding: const EdgeInsets.all(15),
            decoration: BoxDecoration(
              color: heroSurface,
              borderRadius: BorderRadius.circular(22),
              border: Border.all(
                color: scheme.primary.withValues(alpha: dark ? 0.34 : 0.24),
              ),
            ),
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Container(
                        padding: const EdgeInsets.all(11),
                        decoration: BoxDecoration(
                          color: tokens.present.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: tokens.present.withValues(alpha: 0.28),
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              strings.udhaarTotalToGet,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w700,
                                color: tokens.present,
                              ),
                            ),
                            const SizedBox(height: 2),
                            FittedBox(
                              fit: BoxFit.scaleDown,
                              alignment: Alignment.centerLeft,
                              child: AnimatedNumberText(
                                value: overview.totalToReceive,
                                formatter: (v) => AppFormatters.formatInr(v),
                                style: TextStyle(
                                  fontSize: 22,
                                  fontWeight: FontWeight.w900,
                                  color: tokens.present,
                                  fontFeatures: const [
                                    FontFeature.tabularFigures(),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Container(
                        padding: const EdgeInsets.all(11),
                        decoration: BoxDecoration(
                          color: tokens.absent.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: tokens.absent.withValues(alpha: 0.28),
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              strings.udhaarTotalToGive,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w700,
                                color: tokens.absent,
                              ),
                            ),
                            const SizedBox(height: 2),
                            FittedBox(
                              fit: BoxFit.scaleDown,
                              alignment: Alignment.centerLeft,
                              child: AnimatedNumberText(
                                value: overview.totalToGive,
                                formatter: (v) => AppFormatters.formatInr(v),
                                style: TextStyle(
                                  fontSize: 22,
                                  fontWeight: FontWeight.w900,
                                  color: tokens.absent,
                                  fontFeatures: const [
                                    FontFeature.tabularFigures(),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: FilledButton.icon(
                        onPressed: () => AddUdhaarSheet.show(
                          context,
                          initialType: UdhaarType.given,
                        ),
                        icon: const Icon(LucideIcons.arrowUpRight, size: 17),
                        label: Text(
                          strings.udhaarGivenBtn,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () => AddUdhaarSheet.show(
                          context,
                          initialType: UdhaarType.received,
                        ),
                        icon: const Icon(LucideIcons.arrowDownLeft, size: 17),
                        label: Text(
                          strings.udhaarReceivedBtn,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        if (overview.people.isNotEmpty) ...[
          const SizedBox(height: 12),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                for (final pair in [
                  (
                    f: _UdhaarFilter.all,
                    label: '${strings.filterAll} (${overview.people.length})',
                  ),
                  (f: _UdhaarFilter.toGet, label: strings.filterToGet),
                  (f: _UdhaarFilter.toGive, label: strings.filterToGive),
                  (f: _UdhaarFilter.settled, label: strings.filterSettled),
                ]) ...[
                  ChoiceChip(
                    label: Text(pair.label),
                    selected: _filter == pair.f,
                    onSelected: (_) => setState(() => _filter = pair.f),
                  ),
                  const SizedBox(width: 6),
                ],
              ],
            ),
          ),
          if (overview.people.length >= 4) ...[
            const SizedBox(height: 10),
            TextField(
              controller: _searchCtrl,
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(
                hintText: strings.udhaarSearchHint,
                prefixIcon: const Icon(LucideIcons.search, size: 18),
                suffixIcon: _searchCtrl.text.isNotEmpty
                    ? IconButton(
                        onPressed: () {
                          _searchCtrl.clear();
                          setState(() {});
                        },
                        icon: const Icon(LucideIcons.x, size: 17),
                      )
                    : null,
              ),
            ),
          ],
        ],
        const SizedBox(height: 12),
        if (filtered.isEmpty)
          ExpressCard(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                Icon(LucideIcons.bookOpenText, size: 36, color: tokens.muted),
                const SizedBox(height: 10),
                Text(
                  strings.udhaarEmptyTitle,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 15.5,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  strings.udhaarEmptySub,
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 12.5, color: tokens.muted),
                ),
              ],
            ),
          )
        else
          ExpressGroup(
            children: [
              for (final p in filtered)
                _PersonRowCard(
                  person: p,
                  onTap: () => PersonKhataSheet.show(context, p.personKey),
                ),
            ],
          ),
      ],
    );
  }
}

class _PersonRowCard extends StatelessWidget {
  const _PersonRowCard({required this.person, required this.onTap});

  final UdhaarPersonSummary person;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final strings = context.watch<SettingsController>().strings;
    final tokens = context.tokens;
    final isGet = person.netBalance > 0.005;
    final isGive = person.netBalance < -0.005;
    final color = isGet
        ? tokens.present
        : (isGive ? tokens.absent : tokens.muted);
    final statusLabel = isGet
        ? strings.udhaarWillGet
        : (isGive ? strings.udhaarWillGive : strings.udhaarSettled);
    final latestNote = person.entries.isNotEmpty
        ? person.entries.first.note
        : '';

    return ExpressCard(
      onTap: onTap,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      child: Row(
        children: [
          CircleAvatar(
            radius: 20,
            backgroundColor: color.withValues(alpha: 0.16),
            child: Text(
              person.displayName.isNotEmpty
                  ? person.displayName[0].toUpperCase()
                  : '?',
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w900,
                color: color,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  person.displayName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                Text(
                  latestNote.isNotEmpty
                      ? latestNote
                      : '${person.entries.length} ${strings.expenseCount}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: 12, color: tokens.muted),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                person.netBalance.abs() <= 0.005
                    ? AppFormatters.formatInr(0)
                    : AppFormatters.formatInr(person.netBalance.abs()),
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w900,
                  color: color,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
              Text(
                statusLabel,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                  color: color,
                ),
              ),
            ],
          ),
          const SizedBox(width: 4),
          Icon(LucideIcons.chevronRight, size: 18, color: tokens.muted),
        ],
      ),
    );
  }
}
