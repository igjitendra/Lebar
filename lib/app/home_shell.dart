import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:lebar_book/app/floating_nav_bar.dart';
import 'package:lebar_book/core/motion/express_motion.dart';
import 'package:lebar_book/core/widgets/update_dialog.dart';
import 'package:lebar_book/features/lebar_book/pages/lebar_book_page.dart';
import 'package:lebar_book/features/reports_settings/pages/reports_settings_page.dart';
import 'package:lebar_book/features/reports_settings/state/settings_controller.dart';
import 'package:lebar_book/features/room_book/pages/room_book_page.dart';
import 'package:lebar_book/services/app_update_service.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:provider/provider.dart';

class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell>
    with SingleTickerProviderStateMixin {
  int _index = 0;
  final _compact = ValueNotifier<bool>(false);
  late final AnimationController _swap;

  @override
  void initState() {
    super.initState();
    _swap = AnimationController(vsync: this, duration: Express.quick, value: 1);
    WidgetsBinding.instance.addPostFrameCallback((_) => _checkStartupUpdate());
  }

  Future<void> _checkStartupUpdate() async {
    try {
      final outcome = await AppUpdateService.checkForUpdate();
      if (!mounted) return;
      if (outcome.status == UpdateCheckStatus.available &&
          outcome.release != null) {
        await UpdateDialog.show(
          context,
          installed: outcome.installed,
          release: outcome.release!,
        );
      }
    } catch (_) {
      // Ignore transient startup check errors so offline launch stays clean.
    }
  }

  @override
  void dispose() {
    _compact.dispose();
    _swap.dispose();
    super.dispose();
  }

  void _selectTab(int next) {
    if (next == _index) return;
    setState(() => _index = next);
    _compact.value = false;
    if (!MediaQuery.disableAnimationsOf(context)) {
      _swap.forward(from: 0);
    }
  }

  bool _onScroll(ScrollUpdateNotification note) {
    if (note.metrics.axis != Axis.vertical) return false;
    final delta = note.scrollDelta ?? 0;
    if (note.metrics.pixels <= note.metrics.minScrollExtent + 10) {
      _compact.value = false;
    } else if (note.dragDetails != null) {
      if (delta > 5) {
        _compact.value = true;
      } else if (delta < -5) {
        _compact.value = false;
      }
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    final strings = context.watch<SettingsController>().strings;
    final bottomPadding = MediaQuery.viewPaddingOf(context).bottom;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) return;
        if (_index != 0) {
          _selectTab(0);
        } else {
          SystemNavigator.pop();
        }
      },
      child: Scaffold(
        resizeToAvoidBottomInset: false,
        body: SafeArea(
          bottom: false,
          child: Stack(
            children: [
              NotificationListener<ScrollUpdateNotification>(
                onNotification: _onScroll,
                child: AnimatedBuilder(
                  animation: _swap,
                  builder: (context, child) {
                    final t = Express.settle.transform(_swap.value);
                    return Opacity(
                      opacity: (0.4 + 0.6 * t).clamp(0.0, 1.0),
                      child: Transform.scale(
                        scale: 0.985 + 0.015 * t,
                        child: child,
                      ),
                    );
                  },
                  child: IndexedStack(
                    index: _index,
                    children: const [
                      LebarBookPage(),
                      RoomBookPage(),
                      ReportsSettingsPage(),
                    ],
                  ),
                ),
              ),
              Positioned(
                left: 0,
                right: 0,
                bottom: bottomPadding + 14,
                child: Center(
                  child: FloatingNavBar(
                    selectedIndex: _index,
                    onSelect: _selectTab,
                    compact: _compact,
                    items: [
                      FloatingNavItem(
                        icon: LucideIcons.calendarCheck,
                        label: strings.tabLebarBook,
                      ),
                      FloatingNavItem(
                        icon: LucideIcons.house,
                        label: strings.tabRoomBook,
                      ),
                      FloatingNavItem(
                        icon: LucideIcons.chartColumn,
                        label: strings.tabReports,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
