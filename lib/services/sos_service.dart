import 'package:flutter/material.dart';

import 'dart:math';
import '../models/rescue_message.dart';
import '../services/profile_service.dart';
import '../services/location_service.dart';
import 'message_queue_service.dart';
import 'nearby_peer_service.dart';
import 'peer_connection_service.dart';

class SOSResult {
  const SOSResult({required this.created, required this.deliveredCount});

  final bool created;
  final int deliveredCount;
}

class SOSService {
  static String generateMessageId() {
    final random = Random();
    return 'SOS-${DateTime.now().millisecondsSinceEpoch}-${random.nextInt(9999)}';
  }

  // Offline-first SOS packet creation for BLE / Wi-Fi / Mesh relay
  static Future<RescueMessage?> triggerOfflineSOS() async {
    final profile = await ProfileService.getProfile();

    final locationPacket = await LocationService.createLocationPacket(
      profile,
      isEmergency: true,
    );

    if (locationPacket == null) return null;

    final sosMessage = RescueMessage(
      messageId: generateMessageId(),
      type: 'sos',
      senderId: profile.deviceId,
      senderName: profile.username,
      timestamp: DateTime.now().toIso8601String(),
      payload: locationPacket.toJson(),
      hopCount: 0,
      maxHops: 10,
      priority: 'critical',
      status: 'pending',
    );

    await MessageQueueService.saveMessage(sosMessage);

    return sosMessage;
  }

  static Future<SOSResult> sendSOS(BuildContext context, {bool silent = false}) async {
    try {
      // Create offline SOS packet
      final sosMessage = await triggerOfflineSOS();
      int deliveredCount = 0;

      if (sosMessage != null) {
        final peers = await NearbyPeerService.getNearbyPeers();

        if (peers.isNotEmpty) {
          deliveredCount = await PeerConnectionService.broadcastToNearbyPeers(
            peers,
            sosMessage,
          );

          debugPrint(
            'SOS broadcast delivered to $deliveredCount nearby peer(s)',
          );
        }
      }

      final result = SOSResult(
        created: sosMessage != null,
        deliveredCount: deliveredCount,
      );

      if (silent || !context.mounted) return result;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            "Offline SOS triggered. Broadcasting to nearby RescueMesh users.",
          ),
          backgroundColor: Colors.red,
        ),
      );

      return result;
    } catch (e) {
      debugPrint("SOS Failed: $e");

      if (silent || !context.mounted) {
        return const SOSResult(created: false, deliveredCount: 0);
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("SOS Failed: $e"),
          backgroundColor: Colors.orange,
        ),
      );

      return const SOSResult(created: false, deliveredCount: 0);
    }
  }

  static void showMessage(BuildContext context, String message) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }
}
