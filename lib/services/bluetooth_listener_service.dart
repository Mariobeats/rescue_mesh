import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';

import '../models/rescue_message.dart';
import 'classic_mesh_transport_service.dart';
import 'incoming_message_service.dart';
import 'peer_connection_service.dart';
import 'nearby_peer_service.dart';

class BluetoothListenerService {
  static StreamSubscription<List<ScanResult>>? _scanSubscription;
  static final Set<String> _processedMessageIds = {};

  static Future<void> startListening() async {
    await ClassicMeshTransportService.start(onMessage: _handleIncomingMessage);
    await NearbyPeerService.startContinuousDiscovery();

    try {
      if (await FlutterBluePlus.isScanning.first) {
        await FlutterBluePlus.stopScan();
      }

      await FlutterBluePlus.startScan(timeout: const Duration(seconds: 0));
    } on UnsupportedError catch (e) {
      debugPrint("Bluetooth listening unavailable: $e");
      return;
    }

    _scanSubscription = FlutterBluePlus.scanResults.listen((results) async {
      for (final scan in results) {
        try {
          final device = scan.device;

          await device.connect(timeout: const Duration(seconds: 5));

          final services = await device.discoverServices();

          for (final service in services) {
            if (service.uuid.toString() != PeerConnectionService.serviceUUID) {
              continue;
            }

            for (final characteristic in service.characteristics) {
              if (characteristic.uuid.toString() !=
                  PeerConnectionService.messageCharacteristicUUID) {
                continue;
              }

              await characteristic.setNotifyValue(true);

              characteristic.lastValueStream.listen((value) async {
                await _processIncomingData(value);
              });
            }
          }
        } catch (_) {
          // Ignore failed connections
        }
      }
    });
  }

  static Future<void> _processIncomingData(List<int> rawData) async {
    try {
      final decoded = utf8.decode(rawData);
      final jsonMap = jsonDecode(decoded);

      final message = RescueMessage.fromJson(jsonMap);
      await _handleIncomingMessage(message);
    } catch (e) {
      debugPrint('Failed to process incoming RescueMesh packet: $e');
    }
  }

  static Future<void> _handleIncomingMessage(RescueMessage message) async {
    if (_processedMessageIds.contains(message.messageId)) {
      return;
    }

    _processedMessageIds.add(message.messageId);

    await IncomingMessageService.processIncomingMessage(message);

    if (message.hopCount < message.maxHops) {
      final relayedMessage = message.copyWith(hopCount: message.hopCount + 1);

      final peers = await NearbyPeerService.getNearbyPeers();

      if (peers.isNotEmpty) {
        await PeerConnectionService.broadcastToNearbyPeers(
          peers,
          relayedMessage,
        );
      }
    }
  }

  static Future<void> stopListening() async {
    await _scanSubscription?.cancel();
    await ClassicMeshTransportService.stop();
    await FlutterBluePlus.stopScan();
  }
}
