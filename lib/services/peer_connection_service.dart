import 'dart:convert';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';
import '../models/rescue_message.dart';
import '../models/nearby_peer.dart';
import 'classic_mesh_transport_service.dart';

class PeerConnectionService {
  static const int _maxConcurrentBroadcasts = 3;

  static const String serviceUUID = '12345678-1234-1234-1234-123456789abc';

  static const String messageCharacteristicUUID =
      'abcd1234-1234-1234-1234-123456789abc';

  // Connect to nearby device
  static Future<BluetoothDevice> connectToDevice(BluetoothDevice device) async {
    try {
      await device.connect(timeout: const Duration(seconds: 10));
    } catch (_) {}

    return device;
  }

  // Send RescueMessage packet
  static Future<void> sendMessage(
    BluetoothDevice device,
    RescueMessage message,
  ) async {
    final services = await device.discoverServices();

    final matchingServices = services.where(
      (s) => s.uuid.toString() == serviceUUID,
    );

    if (matchingServices.isEmpty) {
      throw Exception('RescueMesh service not found');
    }

    final targetService = matchingServices.first;

    final matchingCharacteristics = targetService.characteristics.where(
      (c) => c.uuid.toString() == messageCharacteristicUUID,
    );

    if (matchingCharacteristics.isEmpty) {
      throw Exception('Message characteristic not found');
    }

    final targetCharacteristic = matchingCharacteristics.first;

    final encoded = utf8.encode(jsonEncode(message.toJson()));

    await targetCharacteristic.write(encoded, withoutResponse: false);
  }

  // Broadcast RescueMessage to all real nearby peers
  static Future<int> broadcastToNearbyPeers(
    List<NearbyPeer> peers,
    RescueMessage message,
  ) async {
    int successCount = 0;

    for (
      var index = 0;
      index < peers.length;
      index += _maxConcurrentBroadcasts
    ) {
      final end = (index + _maxConcurrentBroadcasts).clamp(0, peers.length);
      final batch = peers.sublist(index, end);
      final results = await Future.wait(
        batch.map((peer) => _sendToPeer(peer, message)),
      );

      successCount += results.where((isDelivered) => isDelivered).length;
    }

    return successCount;
  }

  static Future<bool> _sendToPeer(
    NearbyPeer peer,
    RescueMessage message,
  ) async {
    final device = BluetoothDevice.fromId(peer.bluetoothId);

    try {
      final sentViaClassic = await ClassicMeshTransportService.sendMessage(
        peer.bluetoothId,
        message,
      );

      if (sentViaClassic) return true;

      await connectToDevice(device).timeout(const Duration(seconds: 3));
      await sendMessage(device, message).timeout(const Duration(seconds: 3));
      return true;
    } catch (_) {
      // Skip failed peer, continue mesh delivery.
      return false;
    } finally {
      try {
        await device.disconnect().timeout(const Duration(seconds: 2));
      } catch (_) {}
    }
  }
}
