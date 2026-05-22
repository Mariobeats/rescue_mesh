import 'dart:math';
import '../models/supply_request.dart';
import '../models/rescue_message.dart';
import 'profile_service.dart';
import 'message_queue_service.dart';

class SupplyService {
  static String generateRequestId() {
    final random = Random();
    return 'SUP-${DateTime.now().millisecondsSinceEpoch}-${random.nextInt(9999)}';
  }

  static Future<RescueMessage> createSupplyRequest({
    required String type,
    required String description,
    bool isEmergency = false,
  }) async {
    final profile = await ProfileService.getProfile();

    final supplyRequest = SupplyRequest(
      requestId: generateRequestId(),
      senderId: profile.deviceId,
      senderName: profile.username,
      type: type,
      description: description,
      timestamp: DateTime.now().toIso8601String(),
      isEmergency: isEmergency,
    );

    final rescueMessage = RescueMessage(
      messageId: supplyRequest.requestId,
      type: 'supply',
      senderId: profile.deviceId,
      senderName: profile.username,
      timestamp: supplyRequest.timestamp,
      payload: supplyRequest.toJson(),
      hopCount: 0,
      maxHops: 8,
      priority: isEmergency ? 'high' : 'normal',
      status: 'pending',
    );

    await MessageQueueService.saveMessage(
      rescueMessage,
    );

    return rescueMessage;
  }
}