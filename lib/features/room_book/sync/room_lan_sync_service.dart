import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'dart:typed_data';

import 'package:lebar_book/features/room_book/data/room_group.dart';
import 'package:lebar_book/features/room_book/sync/room_sync_codec.dart';

class RoomLanSyncEvent {
  const RoomLanSyncEvent({
    required this.timestamp,
    required this.peerIp,
    required this.summary,
  });

  final DateTime timestamp;
  final String peerIp;
  final String summary;
}

typedef RoomBundleMergeCallback =
    Future<({RoomSyncBundle merged, String logSummary})> Function(
      RoomSyncBundle incoming,
    );

class RoomLanSyncServer {
  RoomLanSyncServer._({
    required HttpServer server,
    required this.token,
    required this.roomId,
    required this.roomName,
    required this.hosts,
  }) : _server = server;

  final HttpServer _server;
  final String token;
  final String roomId;
  final String roomName;
  final List<String> hosts;
  final List<RoomLanSyncEvent> _events = [];
  final StreamController<RoomLanSyncEvent> _eventController =
      StreamController<RoomLanSyncEvent>.broadcast();

  int get port => _server.port;
  List<RoomLanSyncEvent> get events => List.unmodifiable(_events);
  Stream<RoomLanSyncEvent> get eventStream => _eventController.stream;

  RoomLiveSyncEndpoint get endpoint => RoomLiveSyncEndpoint(
    hosts: hosts,
    port: port,
    token: token,
    roomId: roomId,
    roomName: roomName,
  );

  String get qrPayload => RoomSyncCodec.encodeLiveSyncQr(endpoint);

  static bool isPrivateIpv4(InternetAddress addr) {
    if (addr.type != InternetAddressType.IPv4 || addr.isLoopback) return false;
    final octets = addr.rawAddress;
    if (octets.length != 4) return false;
    final a = octets[0];
    final b = octets[1];
    if (a == 10) return true;
    if (a == 192 && b == 168) return true;
    if (a == 172 && b >= 16 && b <= 31) return true;
    return false;
  }

  static int _interfacePriority(String name) {
    final lower = name.toLowerCase();
    if (lower.contains('swlan') || lower.contains('ap')) return 0; // Hotspot
    if (lower.contains('wlan')) return 1; // Wi-Fi
    if (lower.contains('eth')) return 2;
    return 3;
  }

  static Future<List<String>> localPrivateIpv4Addresses() async {
    try {
      final interfaces = await NetworkInterface.list(
        includeLoopback: false,
        includeLinkLocal: false,
        type: InternetAddressType.IPv4,
      );
      interfaces.sort(
        (a, b) =>
            _interfacePriority(a.name).compareTo(_interfacePriority(b.name)),
      );
      final ips = <String>[];
      for (final iface in interfaces) {
        for (final addr in iface.addresses) {
          if (isPrivateIpv4(addr) && !ips.contains(addr.address)) {
            ips.add(addr.address);
          }
        }
      }
      return ips;
    } catch (_) {
      return const [];
    }
  }

  static String _generateToken() {
    const chars = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';
    final rnd = Random.secure();
    return List.generate(16, (_) => chars[rnd.nextInt(chars.length)]).join();
  }

  static Future<RoomLanSyncServer?> start({
    required String roomId,
    required String roomName,
    required RoomBundleMergeCallback onMergeIncoming,
    List<String>? overrideHosts,
    InternetAddress? bindAddress,
  }) async {
    final hosts = overrideHosts ?? await localPrivateIpv4Addresses();
    if (hosts.isEmpty) return null;

    final server = await HttpServer.bind(
      bindAddress ?? InternetAddress.anyIPv4,
      0,
    );
    final token = _generateToken();
    final instance = RoomLanSyncServer._(
      server: server,
      token: token,
      roomId: roomId,
      roomName: roomName,
      hosts: hosts,
    );
    instance._listen(onMergeIncoming);
    return instance;
  }

  /// Constant-time comparison so response timing does not leak the token.
  static bool _tokensMatch(String a, String b) {
    if (a.length != b.length) return false;
    var diff = 0;
    for (var i = 0; i < a.length; i++) {
      diff |= a.codeUnitAt(i) ^ b.codeUnitAt(i);
    }
    return diff == 0;
  }

  void _listen(RoomBundleMergeCallback onMergeIncoming) {
    _server.listen((HttpRequest req) async {
      try {
        // Data endpoints accept the token only via header so it never lands in
        // URLs/logs. `?token=` is still accepted for /ping alone (no data) so
        // roommates on older app versions can keep syncing.
        final isPing = req.method == 'GET' && req.uri.path == '/ping';
        final providedToken =
            req.headers.value('x-lebar-token') ??
            (isPing ? req.uri.queryParameters['token'] : null) ??
            '';
        if (!_tokensMatch(providedToken, token)) {
          req.response
            ..statusCode = HttpStatus.forbidden
            ..write('Forbidden');
          await req.response.close();
          return;
        }

        if (req.method == 'GET' && req.uri.path == '/ping') {
          req.response
            ..statusCode = HttpStatus.ok
            ..headers.contentType = ContentType.json
            ..write(jsonEncode({'ok': true, 'roomId': roomId}));
          await req.response.close();
          return;
        }

        if (req.method == 'POST' && req.uri.path == '/sync') {
          final bytesBuilder = BytesBuilder(copy: false);
          var totalBytes = 0;
          await for (final chunk in req) {
            totalBytes += chunk.length;
            if (totalBytes > 2 * 1024 * 1024) {
              req.response
                ..statusCode = HttpStatus.requestEntityTooLarge
                ..write('Payload too large');
              await req.response.close();
              return;
            }
            bytesBuilder.add(chunk);
          }

          final rawStr = utf8.decode(bytesBuilder.takeBytes());
          final decoded = jsonDecode(rawStr);
          if (decoded is! Map) {
            req.response
              ..statusCode = HttpStatus.badRequest
              ..write('Invalid body');
            await req.response.close();
            return;
          }

          final parsed = RoomSyncCodec.decodeQrPayload(
            (decoded['bundle'] ?? '').toString(),
          );
          if (parsed is! RoomQrParsedOffline ||
              parsed.bundle.room.roomId != roomId) {
            req.response
              ..statusCode = HttpStatus.badRequest
              ..write('Mismatched room bundle');
            await req.response.close();
            return;
          }

          final mergedRes = await onMergeIncoming(parsed.bundle);
          final peerIp = req.connectionInfo?.remoteAddress.address ?? 'peer';
          final ev = RoomLanSyncEvent(
            timestamp: DateTime.now(),
            peerIp: peerIp,
            summary: mergedRes.logSummary,
          );
          _events.insert(0, ev);
          if (!_eventController.isClosed) {
            _eventController.add(ev);
          }

          final responsePayload = RoomSyncCodec.encodeFullTransferText(
            mergedRes.merged,
          );
          req.response
            ..statusCode = HttpStatus.ok
            ..headers.contentType = ContentType.json
            ..write(jsonEncode({'bundle': responsePayload}));
          await req.response.close();
          return;
        }

        req.response
          ..statusCode = HttpStatus.notFound
          ..write('Not found');
        await req.response.close();
      } catch (_) {
        try {
          req.response.statusCode = HttpStatus.internalServerError;
          await req.response.close();
        } catch (_) {}
      }
    });
  }

  Future<void> close() async {
    await _server.close(force: true);
    await _eventController.close();
  }
}

class RoomLanSyncClient {
  const RoomLanSyncClient._();

  static Future<String?> _findReachableHost(
    RoomLiveSyncEndpoint endpoint,
  ) async {
    if (endpoint.hosts.length == 1) return endpoint.hosts.first;

    final completer = Completer<String?>();
    var remaining = endpoint.hosts.length;

    for (final host in endpoint.hosts) {
      unawaited(() async {
        final client = HttpClient()
          ..connectionTimeout = const Duration(seconds: 3);
        try {
          final uri = Uri(
            scheme: 'http',
            host: host,
            port: endpoint.port,
            path: '/ping',
          );
          final req = await client.getUrl(uri);
          req.headers.set('x-lebar-token', endpoint.token);
          final res = await req.close().timeout(const Duration(seconds: 3));
          await res.drain<void>();
          if (res.statusCode == HttpStatus.ok && !completer.isCompleted) {
            completer.complete(host);
          }
        } catch (_) {
          // Ignore unreachable interface.
        } finally {
          client.close(force: true);
          remaining--;
          if (remaining <= 0 && !completer.isCompleted) {
            completer.complete(null);
          }
        }
      }());
    }

    return completer.future;
  }

  static Future<RoomSyncBundle?> syncWithHost({
    required RoomLiveSyncEndpoint endpoint,
    RoomSyncBundle? localBundle,
  }) async {
    final host = await _findReachableHost(endpoint);
    if (host == null) return null;

    final outgoingBundle =
        localBundle ??
        RoomSyncBundle(
          room: RoomGroup(
            roomId: endpoint.roomId,
            roomName: endpoint.roomName.isNotEmpty
                ? endpoint.roomName
                : 'Shared Room',
            roomCode: '',
            createdAtMs: 0,
          ),
          members: const [],
          expenses: const [],
          settlements: const [],
        );

    final encodedBundle = RoomSyncCodec.encodeFullTransferText(outgoingBundle);
    final client = HttpClient()..connectionTimeout = const Duration(seconds: 4);
    try {
      final uri = Uri(
        scheme: 'http',
        host: host,
        port: endpoint.port,
        path: '/sync',
      );
      final req = await client.postUrl(uri);
      req.headers.contentType = ContentType.json;
      req.headers.set('x-lebar-token', endpoint.token);
      req.write(jsonEncode({'bundle': encodedBundle}));

      final res = await req.close().timeout(const Duration(seconds: 6));
      if (res.statusCode != HttpStatus.ok) return null;
      final body = await res.transform(utf8.decoder).join();
      final decoded = jsonDecode(body);
      if (decoded is! Map) return null;
      final parsed = RoomSyncCodec.decodeQrPayload(
        (decoded['bundle'] ?? '').toString(),
      );
      return parsed is RoomQrParsedOffline ? parsed.bundle : null;
    } catch (_) {
      return null;
    } finally {
      client.close(force: true);
    }
  }
}
