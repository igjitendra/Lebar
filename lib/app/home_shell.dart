import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:lebar_book/app/floating_nav_bar.dart';
import 'package:lebar_book/features/lebar_book/pages/lebar_book_page.dart';
import 'package:lebar_book/features/reports_settings/pages/reports_settings_page.dart';
import 'package:lebar_book/features/reports_settings/state/settings_controller.dart';
import 'package:lebar_book/features/room_book/pages/room_book_page.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:provider/provider.dart';

class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    final strings = context.watch<SettingsController>().strings;
    final bottomPadding = MediaQuery.viewPaddingOf(context).bottom;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) return;
        if (_index != 0) {
          setState(() => _index = 0);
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
              IndexedStack(
                index: _index,
                children: const [
                  LebarBookPage(),
                  RoomBookPage(),
                  ReportsSettingsPage(),
                ],
              ),
              Positioned(
                left: 0,
                right: 0,
                bottom: bottomPadding + 14,
                child: Center(
                  child: FloatingNavBar(
                    selectedIndex: _index,
                    onSelect: (i) => setState(() => _index = i),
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
