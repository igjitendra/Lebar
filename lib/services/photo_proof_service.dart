import 'dart:io';
import 'dart:isolate';
import 'dart:typed_data';

import 'package:flutter/foundation.dart' show debugPrint;
import 'package:image/image.dart' as img;
import 'package:image_picker/image_picker.dart';
import 'package:lebar_book/core/utils/date_utils.dart';
import 'package:path_provider/path_provider.dart';

class PhotoProofService {
  const PhotoProofService._();

  static final _picker = ImagePicker();

  static Future<String?> captureAndStamp({
    required ImageSource source,
    String folderName = 'proofs',
    String? tag,
  }) async {
    final picked = await _picker.pickImage(
      source: source,
      imageQuality: 92,
      maxWidth: 1600,
    );
    if (picked == null) return null;

    final now = DateTime.now();
    final docsDir = await getApplicationDocumentsDirectory();
    final monthFolder = AppDateUtils.monthKey(now);
    final outDir = Directory('${docsDir.path}/$folderName/$monthFolder');
    if (!outDir.existsSync()) {
      await outDir.create(recursive: true);
    }

    final fileName =
        '${folderName == 'bills' ? 'bill' : 'proof'}_${now.millisecondsSinceEpoch}.jpg';
    final outPath = '${outDir.path}/$fileName';
    final rawBytes = await File(picked.path).readAsBytes();
    final stampLine = _buildAsciiStamp(now, tag);

    final encoded = await Isolate.run(
      () => _processImageBytes(rawBytes, stampLine),
    );
    if (encoded == null) return null;

    await File(outPath).writeAsBytes(encoded, flush: true);

    // Best-effort cleanup of temp camera cache file if separate.
    try {
      if (picked.path != outPath) {
        final tmp = File(picked.path);
        if (tmp.existsSync() && tmp.path.contains('cache')) {
          await tmp.delete();
        }
      }
    } catch (e) {
      debugPrint('Temp photo cleanup skipped: $e');
    }

    return outPath;
  }

  static String _buildAsciiStamp(DateTime now, String? tag) {
    final ts = AppDateUtils.formatTimestampBanner(now);
    final cleanTag = (tag ?? '').replaceAll(RegExp(r'[^\x20-\x7E]'), '').trim();
    if (cleanTag.isEmpty) return '$ts  |  Lebar Book';
    final clipped = cleanTag.length > 26
        ? '${cleanTag.substring(0, 26)}...'
        : cleanTag;
    return '$ts  |  $clipped';
  }

  static List<int>? _processImageBytes(List<int> bytes, String stampText) {
    final decoded = img.decodeImage(
      bytes is Uint8List ? bytes : _toUint8List(bytes),
    );
    if (decoded == null) return null;

    var working = img.bakeOrientation(decoded);
    if (working.width > 1080) {
      working = img.copyResize(working, width: 1080);
    }

    final barHeight = working.width >= 700 ? 48 : 34;
    final y1 = (working.height - barHeight).clamp(0, working.height);

    img.fillRect(
      working,
      x1: 0,
      y1: y1,
      x2: working.width,
      y2: working.height,
      color: img.ColorUint8.rgba(12, 12, 14, 215),
    );

    final font = working.width >= 680 ? img.arial24 : img.arial14;
    final textY = y1 + ((barHeight - (working.width >= 680 ? 24 : 14)) ~/ 2);

    img.drawString(
      working,
      stampText,
      font: font,
      x: 16,
      y: textY,
      color: img.ColorUint8.rgb(255, 255, 255),
    );

    return img.encodeJpg(working, quality: 78);
  }

  static Uint8List _toUint8List(List<int> bytes) {
    final out = Uint8List(bytes.length);
    for (var i = 0; i < bytes.length; i++) {
      out[i] = bytes[i];
    }
    return out;
  }

  static Future<void> deletePhotoIfExists(String path) async {
    try {
      final file = File(path);
      if (file.existsSync()) await file.delete();
    } catch (e) {
      debugPrint('Could not delete photo $path: $e');
    }
  }
}
