import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:lebar_book/app/theme/app_tokens.dart';
import 'package:lebar_book/core/widgets/express_card.dart';
import 'package:lebar_book/features/reports_settings/state/settings_controller.dart';
import 'package:lebar_book/features/room_book/state/room_controller.dart';
import 'package:lebar_book/features/room_book/sync/room_lan_sync_service.dart';
import 'package:lebar_book/features/room_book/sync/room_sync_codec.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:provider/provider.dart';

class RoomQrScannerSheet extends StatefulWidget {
  const RoomQrScannerSheet({super.key});

  static Future<void> show(BuildContext context) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => const RoomQrScannerSheet(),
    );
  }

  @override
  State<RoomQrScannerSheet> createState() => _RoomQrScannerSheetState();
}

class _RoomQrScannerSheetState extends State<RoomQrScannerSheet> {
  final MobileScannerController _scanner = MobileScannerController(
    formats: const [BarcodeFormat.qrCode],
    detectionSpeed: DetectionSpeed.normal,
  );
  bool _busy = false;
  bool _torchOn = false;
  String? _statusNote;

  @override
  void dispose() {
    _scanner.dispose();
    super.dispose();
  }

  Future<void> _onBarcodeDetect(BarcodeCapture capture) async {
    if (_busy) return;
    for (final barcode in capture.barcodes) {
      final raw = barcode.rawValue;
      if (raw != null && raw.trim().isNotEmpty) {
        await _handlePayload(raw);
        return;
      }
    }
  }

  Future<void> _pickImageAndScan() async {
    if (_busy) return;
    final strings = context.read<SettingsController>().strings;
    final picked = await ImagePicker().pickImage(source: ImageSource.gallery);
    if (picked == null || !mounted) return;
    final capture = await _scanner.analyzeImage(picked.path);
    if (!mounted) return;
    final code = capture?.barcodes
        .map((b) => b.rawValue)
        .whereType<String>()
        .firstWhere((v) => v.trim().isNotEmpty, orElse: () => '');
    if (code == null || code.isEmpty) {
      AppToast.show(context, strings.galleryNoQrFound, isError: true);
      return;
    }
    await _handlePayload(code);
  }

  Future<void> _pasteCodeDialog() async {
    final strings = context.read<SettingsController>().strings;
    final ctrl = TextEditingController();
    final raw = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(strings.pasteSyncCode),
        content: TextField(
          controller: ctrl,
          maxLines: 4,
          autofocus: true,
          decoration: InputDecoration(hintText: strings.pasteCodeHint),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text(strings.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(ctrl.text.trim()),
            child: Text(strings.applySyncCode),
          ),
        ],
      ),
    );
    ctrl.dispose();
    if (raw != null && raw.isNotEmpty && mounted) {
      await _handlePayload(raw);
    }
  }

  Future<void> _handlePayload(String raw) async {
    if (_busy || !mounted) return;
    final strings = context.read<SettingsController>().strings;
    final roomCtrl = context.read<RoomController>();
    final parsed = RoomSyncCodec.decodeQrPayload(raw);

    if (parsed == null) {
      setState(() => _busy = true);
      AppToast.show(context, strings.invalidRoomQrMsg, isError: true);
      await Future<void>.delayed(const Duration(milliseconds: 900));
      if (mounted) setState(() => _busy = false);
      return;
    }

    HapticFeedback.mediumImpact();
    setState(() {
      _busy = true;
      _statusNote = strings.syncingRoomData;
    });

    try {
      if (parsed is RoomQrParsedOffline) {
        final stats = await roomCtrl.mergeRoomBundle(parsed.bundle);
        if (!mounted) return;
        AppToast.show(
          context,
          strings.roomMergedSuccess(
            roomName: parsed.bundle.room.roomName,
            addedExpenses: stats.addedExpenses,
            updatedExpenses: stats.updatedExpenses,
            addedMembers: stats.addedMembers,
            totalExpenses: stats.totalExpenses,
          ),
        );
        Navigator.of(context).pop();
        return;
      }

      if (parsed is RoomQrParsedLiveSync) {
        final endpoint = parsed.endpoint;
        final localBundle = roomCtrl.exportRoomBundle(endpoint.roomId);
        final mergedBundle = await RoomLanSyncClient.syncWithHost(
          endpoint: endpoint,
          localBundle: localBundle,
        );
        if (!mounted) return;
        if (mergedBundle == null) {
          AppToast.show(context, strings.liveSyncConnectFailed, isError: true);
          setState(() {
            _busy = false;
            _statusNote = null;
          });
          return;
        }
        roomCtrl.setLiveSyncEndpoint(endpoint);
        final stats = await roomCtrl.mergeRoomBundle(mergedBundle);
        if (!mounted) return;
        AppToast.show(
          context,
          strings.roomMergedSuccess(
            roomName: mergedBundle.room.roomName,
            addedExpenses: stats.addedExpenses,
            updatedExpenses: stats.updatedExpenses,
            addedMembers: stats.addedMembers,
            totalExpenses: stats.totalExpenses,
          ),
        );
        Navigator.of(context).pop();
      }
    } catch (_) {
      if (mounted) {
        AppToast.show(context, strings.liveSyncConnectFailed, isError: true);
        setState(() {
          _busy = false;
          _statusNote = null;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final strings = context.watch<SettingsController>().strings;
    final tokens = context.tokens;
    final scheme = context.colors;

    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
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
                        strings.scanRoomQr,
                        style: const TextStyle(
                          fontSize: 19,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      Text(
                        strings.cameraScanHint,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(fontSize: 12, color: tokens.muted),
                      ),
                    ],
                  ),
                ),
                IconButton.filledTonal(
                  onPressed: () {
                    setState(() => _torchOn = !_torchOn);
                    _scanner.toggleTorch();
                  },
                  icon: Icon(
                    _torchOn
                        ? LucideIcons.flashlight
                        : LucideIcons.flashlightOff,
                    size: 19,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            ClipRRect(
              borderRadius: BorderRadius.circular(22),
              child: SizedBox(
                height: 270,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    MobileScanner(
                      controller: _scanner,
                      onDetect: _onBarcodeDetect,
                      errorBuilder: (ctx, err) => Container(
                        color: scheme.surfaceContainerHigh,
                        alignment: Alignment.center,
                        padding: const EdgeInsets.all(20),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              LucideIcons.cameraOff,
                              size: 36,
                              color: tokens.muted,
                            ),
                            const SizedBox(height: 10),
                            Text(
                              strings.pickQrFromGallery,
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                                color: tokens.muted,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    IgnorePointer(
                      child: Center(
                        child: Container(
                          width: 190,
                          height: 190,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(22),
                            border: Border.all(color: scheme.primary, width: 3),
                          ),
                        ),
                      ),
                    ),
                    if (_busy && _statusNote != null)
                      Container(
                        color: Colors.black.withValues(alpha: 0.65),
                        alignment: Alignment.center,
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const CircularProgressIndicator(
                              color: Colors.white,
                            ),
                            const SizedBox(height: 12),
                            Text(
                              _statusNote!,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 13.5,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: FilledButton.tonalIcon(
                    onPressed: _busy ? null : _pickImageAndScan,
                    icon: const Icon(LucideIcons.imagePlus, size: 17),
                    label: Text(
                      strings.pickQrFromGallery,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _busy ? null : _pasteCodeDialog,
                    icon: const Icon(LucideIcons.clipboardPaste, size: 17),
                    label: Text(
                      strings.pasteSyncCode,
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
    );
  }
}
