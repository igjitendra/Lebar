import 'dart:async';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:lebar_book/app/theme/app_tokens.dart';
import 'package:lebar_book/core/utils/formatters.dart';
import 'package:lebar_book/core/widgets/express_card.dart';
import 'package:lebar_book/core/widgets/qr_code_box.dart';
import 'package:lebar_book/features/reports_settings/state/settings_controller.dart';
import 'package:lebar_book/features/room_book/data/room_group.dart';
import 'package:lebar_book/features/room_book/state/room_controller.dart';
import 'package:lebar_book/features/room_book/sync/room_lan_sync_service.dart';
import 'package:lebar_book/features/room_book/sync/room_sync_codec.dart';
import 'package:lebar_book/features/room_book/widgets/room_qr_scanner_sheet.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:path_provider/path_provider.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';

class RoomQrSyncSheet extends StatefulWidget {
  const RoomQrSyncSheet({super.key, required this.room});

  final RoomGroup room;

  static Future<void> show(BuildContext context, RoomGroup room) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => RoomQrSyncSheet(room: room),
    );
  }

  @override
  State<RoomQrSyncSheet> createState() => _RoomQrSyncSheetState();
}

class _RoomQrSyncSheetState extends State<RoomQrSyncSheet> {
  final _qrCardKey = GlobalKey();
  int _mode = 0; // 0 = Offline QR, 1 = Live LAN Sync
  bool _sharing = false;
  bool _startingServer = false;
  RoomLanSyncServer? _server;
  StreamSubscription<RoomLanSyncEvent>? _eventSub;
  final List<RoomLanSyncEvent> _events = [];

  @override
  void dispose() {
    _eventSub?.cancel();
    _server?.close();
    super.dispose();
  }

  Future<void> _startLanServer() async {
    if (_startingServer || _server != null) return;
    setState(() => _startingServer = true);
    final roomCtrl = context.read<RoomController>();
    final strings = context.read<SettingsController>().strings;

    try {
      final server = await RoomLanSyncServer.start(
        roomId: widget.room.roomId,
        roomName: widget.room.roomName,
        onMergeIncoming: (incoming) async {
          final stats = await roomCtrl.mergeRoomBundle(
            incoming,
            activateRoom: false,
          );
          final refreshed = roomCtrl.exportRoomBundle(widget.room.roomId)!;
          final summaryText = strings.t('+${stats.addedExpenses} नए • कुल ${stats.totalExpenses} खर्चे', '+${stats.addedExpenses} new • ${stats.totalExpenses} expenses', '+{0} new • {1} expenses', [stats.addedExpenses, stats.totalExpenses]);
          return (merged: refreshed, logSummary: summaryText);
        },
      );
      if (!mounted) {
        await server?.close();
        return;
      }
      setState(() {
        _server = server;
        _startingServer = false;
      });
      if (server != null) {
        _eventSub = server.eventStream.listen((ev) {
          if (!mounted) return;
          HapticFeedback.mediumImpact();
          setState(() => _events.insert(0, ev));
        });
      }
    } catch (_) {
      if (mounted) setState(() => _startingServer = false);
    }
  }

  Future<void> _restartLanServer() async {
    await _eventSub?.cancel();
    _eventSub = null;
    await _server?.close();
    if (!mounted) return;
    setState(() => _server = null);
    await _startLanServer();
  }

  Future<void> _shareQrImage() async {
    setState(() => _sharing = true);
    try {
      final boundary =
          _qrCardKey.currentContext?.findRenderObject()
              as RenderRepaintBoundary?;
      if (boundary == null) return;
      final image = await boundary.toImage(pixelRatio: 3.0);
      final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
      if (byteData == null) return;
      final tmpDir = await getTemporaryDirectory();
      final outFile = File(
        '${tmpDir.path}/lebar_room_qr_${DateTime.now().millisecondsSinceEpoch}.png',
      );
      await outFile.writeAsBytes(byteData.buffer.asUint8List(), flush: true);
      if (!mounted) return;
      final strings = context.read<SettingsController>().strings;
      await Share.shareXFiles(
        [XFile(outFile.path, mimeType: 'image/png')],
        subject: '${widget.room.roomName} QR',
        text: strings.t('Lebar Book में रूम "${widget.room.roomName}" स्कैन कर जुड़ें (कोड: ${widget.room.roomCode})', 'Scan in Lebar Book to join "${widget.room.roomName}" (Code: ${widget.room.roomCode})', 'Scan in Lebar Book to join "{0}" (Code: {1})', [widget.room.roomName, widget.room.roomCode]),
      );
    } finally {
      if (mounted) setState(() => _sharing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsController>();
    final strings = settings.strings;
    final roomCtrl = context.watch<RoomController>();
    final tokens = context.tokens;
    final scheme = context.colors;

    final bundle = roomCtrl.exportRoomBundle(widget.room.roomId);
    final summary = roomCtrl.summaryForRoom(widget.room.roomId);
    final encoded = bundle != null
        ? RoomSyncCodec.encodeOfflineQr(bundle)
        : null;
    final fullCode = bundle != null
        ? RoomSyncCodec.encodeFullTransferText(bundle)
        : '';

    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          strings.qrShareAndSync,
                          style: const TextStyle(
                            fontSize: 19,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                        Text(
                          '${widget.room.roomName} • ${bundle?.members.length ?? 0} ${strings.membersLabel}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(fontSize: 12, color: tokens.muted),
                        ),
                      ],
                    ),
                  ),
                  FilledButton.tonalIcon(
                    onPressed: () {
                      Navigator.of(context).pop();
                      RoomQrScannerSheet.show(context);
                    },
                    icon: const Icon(LucideIcons.scanLine, size: 17),
                    label: Text(strings.scanQrShort),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              SegmentedButton<int>(
                showSelectedIcon: false,
                segments: [
                  ButtonSegment(
                    value: 0,
                    icon: const Icon(LucideIcons.qrCode, size: 16),
                    label: Text(
                      strings.offlineQrTab,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  ButtonSegment(
                    value: 1,
                    icon: const Icon(LucideIcons.wifi, size: 16),
                    label: Text(
                      strings.liveWifiSyncTab,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
                selected: {_mode},
                onSelectionChanged: (v) {
                  final next = v.first;
                  setState(() => _mode = next);
                  if (next == 1) _startLanServer();
                },
              ),
              const SizedBox(height: 14),
              if (_mode == 0 && encoded != null) ...[
                Center(
                  child: RepaintBoundary(
                    key: _qrCardKey,
                    child: Container(
                      padding: const EdgeInsets.fromLTRB(18, 16, 18, 14),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(24),
                        border: Border.all(
                          color: Colors.black.withValues(alpha: 0.08),
                        ),
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            widget.room.roomName,
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w900,
                              color: Color(0xFF111827),
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '${AppFormatters.formatInr(summary.totalSpend)} • ${bundle!.expenses.length} ${strings.expenseCount}',
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: Color(0xFF4B5563),
                            ),
                          ),
                          const SizedBox(height: 12),
                          QrCodeBox(
                            data: encoded.payload,
                            size: 210,
                            background: Colors.white,
                          ),
                          const SizedBox(height: 10),
                          Text(
                            'Lebar Book • ${widget.room.roomCode}',
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w800,
                              color: Color(0xFF16A34A),
                              letterSpacing: 0.5,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  strings.offlineQrHint,
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 12, color: tokens.muted),
                ),
                if (encoded.isTruncated) ...[
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: tokens.halfDay.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      strings.qrTruncatedNote(
                        encoded.includedExpenses,
                        encoded.totalExpenses,
                      ),
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                        color: tokens.halfDay,
                      ),
                    ),
                  ),
                ],
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                      child: FilledButton.icon(
                        onPressed: _sharing ? null : _shareQrImage,
                        icon: _sharing
                            ? const SizedBox(
                                width: 16,
                                height: 16,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.white,
                                ),
                              )
                            : const Icon(LucideIcons.share2, size: 17),
                        label: Text(
                          strings.sendQrWhatsApp,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () {
                          Clipboard.setData(ClipboardData(text: fullCode));
                          AppToast.show(context, strings.codeCopiedMsg);
                        },
                        icon: const Icon(LucideIcons.copy, size: 17),
                        label: Text(
                          strings.copySyncCode,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ),
                  ],
                ),
              ] else if (_mode == 1) ...[
                if (_startingServer)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 42),
                    child: Center(child: CircularProgressIndicator()),
                  )
                else if (_server == null)
                  ExpressCard(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      children: [
                        Icon(
                          LucideIcons.wifiOff,
                          size: 36,
                          color: tokens.halfDay,
                        ),
                        const SizedBox(height: 10),
                        Text(
                          strings.noWifiHotspotDetected,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          strings.wifiHotspotSteps,
                          textAlign: TextAlign.center,
                          style: TextStyle(fontSize: 12.5, color: tokens.muted),
                        ),
                        const SizedBox(height: 14),
                        FilledButton.icon(
                          onPressed: _restartLanServer,
                          icon: const Icon(LucideIcons.refreshCw, size: 17),
                          label: Text(strings.retryLabel),
                        ),
                      ],
                    ),
                  )
                else ...[
                  Center(child: QrCodeBox(data: _server!.qrPayload, size: 205)),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: tokens.present.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(LucideIcons.wifi, size: 16, color: tokens.present),
                        const SizedBox(width: 8),
                        Flexible(
                          child: Text(
                            '${strings.syncServerActive} • ${_server!.hosts.first}:${_server!.port}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w800,
                              color: tokens.present,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    strings.liveSyncGuide,
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 12, color: tokens.muted),
                  ),
                  if (_events.isNotEmpty) ...[
                    const SizedBox(height: 12),
                    for (final ev in _events.take(4))
                      Padding(
                        padding: const EdgeInsets.only(bottom: 6),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            color: scheme.surfaceContainerHigh,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Row(
                            children: [
                              Icon(
                                LucideIcons.circleCheckBig,
                                size: 16,
                                color: tokens.present,
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  '${ev.peerIp} • ${ev.summary}',
                                  style: const TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                  ],
                ],
              ],
            ],
          ),
        ),
      ),
    );
  }
}
