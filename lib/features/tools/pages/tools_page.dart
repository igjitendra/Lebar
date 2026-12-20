import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:lebar_book/app/theme/app_tokens.dart';
import 'package:lebar_book/core/motion/express_motion.dart';
import 'package:lebar_book/features/reports_settings/pages/settings_page.dart';
import 'package:lebar_book/features/reports_settings/state/settings_controller.dart';
import 'package:lebar_book/features/tools/widgets/budget_view.dart';
import 'package:lebar_book/features/tools/widgets/checklist_view.dart';
import 'package:lebar_book/features/tools/widgets/udhaar_view.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:provider/provider.dart';

class ToolsPage extends StatefulWidget {
  const ToolsPage({super.key, this.tabNotifier});

  final ValueNotifier<int>? tabNotifier;

  @override
  State<ToolsPage> createState() => _ToolsPageState();
}

class _ToolsPageState extends State<ToolsPage> {
  late final ValueNotifier<int> _fallbackNotifier = ValueNotifier<int>(0);

  ValueNotifier<int> get _notifier => widget.tabNotifier ?? _fallbackNotifier;

  @override
  void dispose() {
    _fallbackNotifier.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final strings = context.watch<SettingsController>().strings;
    final tokens = context.tokens;

    return SafeArea(
      child: ValueListenableBuilder<int>(
        valueListenable: _notifier,
        builder: (context, activeSubTab, _) {
          return SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 110),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            strings.toolsTitle,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 25,
                              fontWeight: FontWeight.w900,
                              letterSpacing: -0.5,
                            ),
                          ),
                          Text(
                            strings.toolsSubtitle,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w600,
                              color: tokens.muted,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    const SettingsIconButton(),
                  ],
                ),
                const SizedBox(height: 12),
                SegmentedButton<int>(
                  showSelectedIcon: false,
                  style: SegmentedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(horizontal: 6),
                    visualDensity: VisualDensity.compact,
                  ),
                  segments: [
                    ButtonSegment<int>(
                      value: 0,
                      icon: const Icon(LucideIcons.handCoins, size: 16),
                      label: Text(
                        strings.udhaarTabLabel,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    ButtonSegment<int>(
                      value: 1,
                      icon: const Icon(LucideIcons.listChecks, size: 16),
                      label: Text(
                        strings.checklistTabLabel,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    ButtonSegment<int>(
                      value: 2,
                      icon: const Icon(LucideIcons.pieChart, size: 16),
                      label: Text(
                        strings.budgetTabLabel,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                  selected: {activeSubTab.clamp(0, 2)},
                  onSelectionChanged: (values) {
                    HapticFeedback.selectionClick();
                    _notifier.value = values.first;
                  },
                ),
                const SizedBox(height: 14),
                AnimatedSwitcher(
                  duration: Express.fast,
                  switchInCurve: Express.settle,
                  switchOutCurve: Express.settle,
                  child: switch (activeSubTab) {
                    0 => const KeyedSubtree(
                      key: ValueKey('tools_udhaar'),
                      child: UdhaarView(),
                    ),
                    1 => const KeyedSubtree(
                      key: ValueKey('tools_checklist'),
                      child: ChecklistView(),
                    ),
                    _ => const KeyedSubtree(
                      key: ValueKey('tools_budget'),
                      child: BudgetView(),
                    ),
                  },
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
