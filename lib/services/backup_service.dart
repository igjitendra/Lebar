import 'dart:convert';
import 'dart:io';
import 'dart:isolate';

import 'package:archive/archive.dart';
import 'package:file_picker/file_picker.dart';
import 'package:lebar_book/core/database/local_store.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

class BackupService {
  const BackupService._();

  static const _backupJsonName = 'backup.json';
  static const _mediaPrefix = 'files';

  static Future<File> createZipBackup() async {
    final payload = LocalStore.exportBackupPayload();
    final tmpDir = await getTemporaryDirectory();
    final now = DateTime.now();
    final stamp =
        '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}_'
        '${now.hour.toString().padLeft(2, '0')}${now.minute.toString().padLeft(2, '0')}';
    final outPath = '${tmpDir.path}/lebar_book_backup_$stamp.zip';

    await Isolate.run(() => _packZipIsolate(payload, outPath));
    return File(outPath);
  }

  static Future<void> exportAndShareZip() async {
    final file = await createZipBackup();
    await Share.shareXFiles([
      XFile(file.path, mimeType: 'application/zip'),
    ], subject: 'Lebar Book Backup');
  }

  static Future<bool> pickAndRestoreBackup() async {
    final result = await FilePicker.platform.pickFiles(
      dialogTitle: 'Select Lebar Book Backup (.zip or .json)',
      type: FileType.any,
    );
    if (result == null || result.files.isEmpty) return false;

    final path = result.files.single.path;
    if (path == null) return false;

    final docsDir = await getApplicationDocumentsDirectory();
    final bytes = await File(path).readAsBytes();

    final isZip = bytes.length >= 4 && bytes[0] == 0x50 && bytes[1] == 0x4B;

    final Map<String, dynamic>? restoredPayload;
    if (isZip) {
      restoredPayload = await Isolate.run(
        () => _unpackZipIsolate(bytes, docsDir.path),
      );
    } else {
      final rawText = utf8.decode(bytes, allowMalformed: true);
      final decoded = jsonDecode(rawText);
      restoredPayload = decoded is Map
          ? Map<String, dynamic>.from(decoded)
          : null;
    }

    if (restoredPayload == null) {
      throw const FormatException('Invalid backup archive');
    }

    await LocalStore.restoreBackupPayload(restoredPayload);
    return true;
  }

  static void _packZipIsolate(Map<String, Object?> payload, String outPath) {
    final archive = Archive();
    final packedMap = <String, String>{};

    Object? transform(Object? node) => switch (node) {
      Map() => {
        for (final entry in node.entries)
          '${entry.key}': transform(entry.value),
      },
      List() => [for (final item in node) transform(item)],
      String() => _packFileIfLocal(node, packedMap, archive),
      _ => node,
    };

    final updatedPayload = transform(payload);
    final jsonText = const JsonEncoder.withIndent('  ').convert(updatedPayload);
    final jsonBytes = utf8.encode(jsonText);
    archive.addFile(ArchiveFile(_backupJsonName, jsonBytes.length, jsonBytes));

    final zipBytes = ZipEncoder().encode(archive);
    File(outPath).writeAsBytesSync(zipBytes, flush: true);
  }

  static String _packFileIfLocal(
    String value,
    Map<String, String> packedMap,
    Archive archive,
  ) {
    final looksLikePath =
        value.length > 3 &&
        !value.contains('\n') &&
        (value.startsWith('/') || RegExp(r'^[A-Za-z]:[\\/]').hasMatch(value));
    if (!looksLikePath) return value;

    final file = File(value);
    if (!file.existsSync()) return value;

    final existing = packedMap[value];
    if (existing != null) return existing;

    final normalized = value.replaceAll(r'\', '/');
    final segments = normalized.split('/');
    final folder = segments.length > 1
        ? segments[segments.length - 2]
        : 'media';
    final fileName = segments.last;
    var archivePath = '$_mediaPrefix/$folder/$fileName';
    var suffix = 2;
    while (packedMap.values.contains(archivePath)) {
      archivePath = '$_mediaPrefix/$folder/${suffix}_$fileName';
      suffix++;
    }

    final fileBytes = file.readAsBytesSync();
    archive.addFile(ArchiveFile(archivePath, fileBytes.length, fileBytes));
    packedMap[value] = archivePath;
    return archivePath;
  }

  static Map<String, dynamic>? _unpackZipIsolate(
    List<int> zipBytes,
    String targetDocsDir,
  ) {
    final archive = ZipDecoder().decodeBytes(zipBytes);
    final placed = <String, String>{};
    String? jsonRaw;

    for (final entry in archive) {
      final name = entry.name.replaceAll(r'\', '/');
      if (!entry.isFile) continue;

      if (name == _backupJsonName) {
        final content = entry.readBytes();
        if (content != null) {
          jsonRaw = utf8.decode(content, allowMalformed: true);
        }
        continue;
      }

      if (!name.startsWith('$_mediaPrefix/')) continue;
      final relative = name.substring(_mediaPrefix.length + 1);
      if (relative.split('/').any((part) => part.isEmpty || part == '..')) {
        continue;
      }

      final bytes = entry.readBytes();
      if (bytes == null) continue;
      final destFile = File('$targetDocsDir/restored/$relative');
      destFile.parent.createSync(recursive: true);
      destFile.writeAsBytesSync(bytes, flush: true);
      placed[name] = destFile.path;
    }

    if (jsonRaw == null) return null;
    final decoded = jsonDecode(jsonRaw);
    if (decoded is! Map) return null;

    Object? restorePaths(Object? node) => switch (node) {
      Map() => {
        for (final e in node.entries) '${e.key}': restorePaths(e.value),
      },
      List() => [for (final item in node) restorePaths(item)],
      String() => placed[node] ?? node,
      _ => node,
    };

    final mapped = restorePaths(decoded);
    return mapped is Map ? Map<String, dynamic>.from(mapped) : null;
  }
}
