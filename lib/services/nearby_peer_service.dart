import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_bluetooth_serial/flutter_bluetooth_serial.dart'
    as classic_bt;

import '../models/nearby_peer.dart';
import 'mesh_permission_service.dart';

class NearbyPeerService {
  static final StreamController<List<NearbyPeer>> _peersController =
      StreamController<List<NearbyPeer>>.broadcast();
  static final Map<String, NearbyPeer> _peersByAddress = {};

  static StreamSubscription<classic_bt.BluetoothDiscoveryResult>?
  _discoverySubscription;
  static Timer? _restartTimer;
  static bool _isStarted = false;
  static bool _isDiscovering = false;

  static Stream<List<NearbyPeer>> get peersStream => _peersController.stream;

  static String getSignalStrengthLabel(int rssi) {
    if (rssi >= -60) return 'Strong';
    if (rssi >= -80) return 'Nearby';
    return 'Weak';
  }

  static Future<void> startContinuousDiscovery() async {
    if (_isStarted) return;
    _isStarted = true;

    await MeshPermissionService.requestMeshPermissions();
    await _requestDiscoverableMode();
    await _loadBondedDevices();
    await _startDiscoveryCycle();

    _restartTimer?.cancel();
    _restartTimer = Timer.periodic(const Duration(seconds: 18), (_) {
      _startDiscoveryCycle();
      _pruneStalePeers();
    });
  }

  static Future<List<NearbyPeer>> getNearbyPeers() async {
    await startContinuousDiscovery();

    // If no peers are found yet, wait briefly (1s instead of 2s) to capture initial advertising packets
    if (_peersByAddress.isEmpty) {
      await Future<void>.delayed(const Duration(seconds: 1));
    }

    return _sortedPeers();
  }

  static Future<void> stopContinuousDiscovery() async {
    _restartTimer?.cancel();
    _restartTimer = null;
    _isStarted = false;
    _isDiscovering = false;
    await _discoverySubscription?.cancel();
    _discoverySubscription = null;

    try {
      await classic_bt.FlutterBluetoothSerial.instance.cancelDiscovery();
    } catch (_) {}
  }

  static Future<void> _startDiscoveryCycle() async {
    if (_isDiscovering) return;
    _isDiscovering = true;

    try {
      await _discoverySubscription?.cancel();
      await classic_bt.FlutterBluetoothSerial.instance.cancelDiscovery();
    } catch (_) {}

    try {
      _discoverySubscription = classic_bt.FlutterBluetoothSerial.instance
          .startDiscovery()
          .listen(
            _upsertDiscoveryResult,
            onError: (error) {
              debugPrint('Classic Bluetooth discovery failed: $error');
              _isDiscovering = false;
            },
            onDone: () {
              _isDiscovering = false;
            },
          );
    } catch (e) {
      debugPrint('Classic Bluetooth discovery unavailable: $e');
      _isDiscovering = false;
    }
  }

  static Future<void> _loadBondedDevices() async {
    try {
      final devices = await classic_bt.FlutterBluetoothSerial.instance
          .getBondedDevices();

      for (final device in devices) {
        _upsertPeer(
          NearbyPeer(
            deviceId: device.address,
            username: _displayName(device.name, device.address),
            bluetoothId: device.address,
            rssi: -65,
            signalStrength: 'Paired',
            lastSeen: DateTime.now().toIso8601String(),
          ),
        );
      }
    } catch (e) {
      debugPrint('Unable to load bonded devices: $e');
    }
  }

  static Future<void> _requestDiscoverableMode() async {
    try {
      await classic_bt.FlutterBluetoothSerial.instance.requestDiscoverable(
        3600,
      );
    } catch (e) {
      debugPrint('Unable to request Bluetooth discoverable mode: $e');
    }
  }

  static void _upsertDiscoveryResult(
    classic_bt.BluetoothDiscoveryResult result,
  ) {
    final device = result.device;
    _upsertPeer(
      NearbyPeer(
        deviceId: device.address,
        username: _displayName(device.name, device.address),
        bluetoothId: device.address,
        rssi: result.rssi,
        signalStrength: getSignalStrengthLabel(result.rssi),
        lastSeen: DateTime.now().toIso8601String(),
      ),
    );
  }

  static void _upsertPeer(NearbyPeer peer) {
    _peersByAddress[peer.bluetoothId] = peer;
    _emitPeers();
  }

  static void _pruneStalePeers() {
    final cutoff = DateTime.now().subtract(const Duration(minutes: 2));

    _peersByAddress.removeWhere((_, peer) {
      final lastSeen = DateTime.tryParse(peer.lastSeen);
      return lastSeen == null || lastSeen.isBefore(cutoff);
    });

    _emitPeers();
  }

  static void _emitPeers() {
    if (!_peersController.isClosed) {
      _peersController.add(_sortedPeers());
    }
  }

  static List<NearbyPeer> _sortedPeers() {
    final peers = _peersByAddress.values.toList();
    peers.sort((a, b) => b.rssi.compareTo(a.rssi));
    return peers;
  }

  static String _displayName(String? name, String address) {
    final trimmed = name?.trim();
    if (trimmed != null && trimmed.isNotEmpty) return trimmed;
    final suffix = address.length >= 5
        ? address.substring(address.length - 5)
        : address;
    return 'RescueMesh $suffix';
  }
}
