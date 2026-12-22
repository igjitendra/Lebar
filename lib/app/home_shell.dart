import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:lebar_book/app/app_lock_gate.dart';
import 'package:lebar_book/app/floating_nav_bar.dart';
import 'package:lebar_book/core/motion/express_motion.dart';
import 'package:lebar_book/core/utils/date_utils.dart';
import 'package:lebar_book/core/widgets/update_dialog.dart';
import 'package:lebar_book/features/lebar_book/pages/lebar_book_page.dart';
import 'package:lebar_book/features/lebar_book/state/attendance_controller.dart';
import 'package:lebar_book/features/lebar_book/widgets/day_entry_sheet.dart';
import 'package:lebar_book/features/reports_settings/pages/reports_settings_page.dart';
import 'package:lebar_book/features/reports_settings/state/settings_controller.dart';
import 'package:lebar_book/features/room_book/pages/room_book_page.dart';
import 'package:lebar_book/features/room_book/state/room_controller.dart';
import 'package:lebar_book/features/room_book/widgets/add_expense_sheet.dart';
import 'package:lebar_book/features/room_book/widgets/manage_room_sheet.dart';
import 'package:lebar_book/features/tools/data/udhaar_entry.dart';
import 'package:lebar_book/features/tools/pages/tools_page.dart';
import 'package:lebar_book/features/tools/widgets/add_udhaar_sheet.dart';
import 'package:lebar_book/services/app_review_service.dart';
import 'package:lebar_book/services/app_update_service.dart';
import 'package:lebar_book/services/widget_bridge_service.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:provider/provider.dart';

class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell>
    with SingleTickerProviderStateMixin, WidgetsBindingObserver {
  int _index = 0;
  final _compact = ValueNotifier<bool>(false);
  final _toolsSubTabNotifier = ValueNotifier<int>(0);
  late final AnimationController _swap;
  Timer? _widgetSyncTimer;
  bool _scheduledQuickCheck = false;
  bool _showingMandatoryUpdate = false;
  SettingsController? _settingsCtrl;
  AttendanceController? _attendanceCtrl;
  RoomController? _roomCtrl;

  @override
  void initState() {
    super.initState();
    _swap = AnimationController(vsync: this, duration: Express.quick, value: 1);
    WidgetsBinding.instance.addObserver(this);
    QuickActionHub.instance.addListener(_scheduleQuickActionCheck);
    AppLockGate.isLockedNotifier.addListener(_onLockStateChanged);
    AppUpdateService.registerCallbacks(
      onMandatoryBlocked: _showMandatoryUpdateBarrier,
      onFlexibleDownloaded: _showFlexibleDownloadedBarrier,
    );
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _attachStoreSync();
      _syncWidgetsAndConsumeOps();
      _scheduleQuickActionCheck();
      unawaited(AppReviewService.markInstallSeenIfNeeded());
      _checkStartupUpdate();
    });
  }

  void _onLockStateChanged() {
    _scheduleQuickActionCheck();
    if (!AppLockGate.isLockedNotifier.value && mounted) {
      _checkStartupUpdate();
      unawaited(AppReviewService.resumeDeferredIfAny());
    }
  }

  void _attachStoreSync() {
    if (!mounted) return;
    _settingsCtrl ??= context.read<SettingsController>()
      ..addListener(_scheduleWidgetSync);
    _attendanceCtrl ??= context.read<AttendanceController>()
      ..addListener(_scheduleWidgetSync);
    _roomCtrl ??= context.read<RoomController>()
      ..addListener(_scheduleWidgetSync);
  }

  void _scheduleWidgetSync() {
    _widgetSyncTimer?.cancel();
    _widgetSyncTimer = Timer(const Duration(milliseconds: 90), () {
      if (!mounted) return;
      WidgetBridgeService.syncSnapshot(
        attendance: context.read<AttendanceController>(),
        room: context.read<RoomController>(),
        settings: context.read<SettingsController>(),
      );
    });
  }

  Future<void> _syncWidgetsAndConsumeOps() async {
    if (!mounted) return;
    await WidgetBridgeService.consumeAndSync(
      attendance: context.read<AttendanceController>(),
      room: context.read<RoomController>(),
      settings: context.read<SettingsController>(),
    );
  }

  void _scheduleQuickActionCheck() {
    if (!mounted) return;
    if (QuickActionHub.instance.pending == null) return;
    if (AppLockGate.isLockedNotifier.value) return;
    if (_scheduledQuickCheck) return;
    _scheduledQuickCheck = true;
    WidgetsBinding.instance.scheduleFrame();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _scheduledQuickCheck = false;
      _consumeQuickAction();
    });
  }

  void _consumeQuickAction() {
    if (!mounted || AppLockGate.isLockedNotifier.value) return;
    final action = QuickActionHub.instance.consume();
    if (action == null) return;

    Navigator.of(context).popUntil((route) => route.isFirst);

    final attendance = context.read<AttendanceController>();
    final roomCtrl = context.read<RoomController>();
    final today = AppDateUtils.dateOnly(DateTime.now());

    switch (action) {
      case QuickActionType.openHome:
        _selectTab(0);
      case QuickActionType.markAttendance:
        _selectTab(0);
        attendance.jumpToTodayMonth();
        DayEntrySheet.show(
          context,
          date: today,
          existing: attendance.entryForDate(today),
        );
      case QuickActionType.addAdvance:
        _selectTab(0);
        attendance.jumpToTodayMonth();
        DayEntrySheet.show(
          context,
          date: today,
          existing: attendance.entryForDate(today),
          autoFocusAdvance: true,
        );
      case QuickActionType.openRoom:
        _selectTab(1);
      case QuickActionType.addRoomExpense:
        _selectTab(1);
        final room = roomCtrl.activeRoom;
        if (room == null) {
          CreateRoomSheet.show(context);
        } else {
          final activeMembers = roomCtrl.membersForRoom(
            room.roomId,
            activeOnly: true,
          );
          final allMembers = roomCtrl.membersForRoom(room.roomId);
          AddExpenseSheet.show(
            context,
            roomId: room.roomId,
            members: activeMembers.isNotEmpty ? activeMembers : allMembers,
          );
        }
      case QuickActionType.addUdhaar:
        _toolsSubTabNotifier.value = 0;
        _selectTab(2);
        AddUdhaarSheet.show(context, initialType: UdhaarType.given);
      case QuickActionType.openChecklist:
        _toolsSubTabNotifier.value = 1;
        _selectTab(2);
      case QuickActionType.openBudget:
        _toolsSubTabNotifier.value = 2;
        _selectTab(2);
      case QuickActionType.openTools:
        _selectTab(2);
      case QuickActionType.openReports:
        _selectTab(3);
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && mounted) {
      _syncWidgetsAndConsumeOps();
      _scheduleQuickActionCheck();
      _checkStartupUpdate();
      unawaited(AppReviewService.resumeDeferredIfAny());
    }
  }

  Future<void> _checkStartupUpdate() async {
    if (AppLockGate.isLockedNotifier.value) return;
    try {
      final outcome = await AppUpdateService.checkAndStartImmediateUpdate();
      if (!mounted || AppLockGate.isLockedNotifier.value) return;
      if (outcome == PlayUpdateResult.downloadedReady) {
        await _showFlexibleDownloadedBarrier();
      } else if (AppUpdateService.requiresMandatoryBarrier(outcome)) {
        await _showMandatoryUpdateBarrier();
      }
    } catch (_) {
      // Ignore transient startup check errors so offline launch stays clean.
    }
  }

  Future<void> _showMandatoryUpdateBarrier() =>
      _openUpdateBarrier(downloadedReady: false);

  Future<void> _showFlexibleDownloadedBarrier() =>
      _openUpdateBarrier(downloadedReady: true);

  Future<void> _openUpdateBarrier({required bool downloadedReady}) async {
    if (!mounted || _showingMandatoryUpdate) return;
    _showingMandatoryUpdate = true;
    try {
      final info = await AppUpdateService.getInstalledAppInfo();
      if (!mounted) return;
      await UpdateDialog.showMandatory(
        context,
        installed: info,
        downloadedReady: downloadedReady,
      );
    } finally {
      _showingMandatoryUpdate = false;
    }
  }

  @override
  void dispose() {
    AppUpdateService.registerCallbacks();
    _widgetSyncTimer?.cancel();
    _settingsCtrl?.removeListener(_scheduleWidgetSync);
    _attendanceCtrl?.removeListener(_scheduleWidgetSync);
    _roomCtrl?.removeListener(_scheduleWidgetSync);
    QuickActionHub.instance.removeListener(_scheduleQuickActionCheck);
    AppLockGate.isLockedNotifier.removeListener(_onLockStateChanged);
    WidgetsBinding.instance.removeObserver(this);
    _compact.dispose();
    _toolsSubTabNotifier.dispose();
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
    if (next == 3) {
      AppReviewService.triggerFromContext(context);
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
                    children: [
                      const LebarBookPage(),
                      const RoomBookPage(),
                      ToolsPage(tabNotifier: _toolsSubTabNotifier),
                      const ReportsSettingsPage(),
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
                        icon: LucideIcons.walletCards,
                        label: strings.tabTools,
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
