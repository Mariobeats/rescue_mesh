import '../models/rescue_message.dart';
import 'message_queue_service.dart';
import 'mesh_relay_service.dart';

class IncomingMessageService {
  // Process incoming RescueMesh packet
  static Future<RescueMessage?> processIncomingMessage(
    RescueMessage message,
  ) async {
    // Get existing queue
    final existingMessages =
        await MessageQueueService.getPendingMessages();

    // Duplicate prevention
    final alreadyExists = existingMessages.any(
      (m) => m.messageId == message.messageId,
    );

    if (alreadyExists) {
      return null;
    }

    // Save received message
    await MessageQueueService.saveMessage(
      message.copyWith(
        status: 'received',
      ),
    );

    // Relay if possible
    final relayedMessage =
        await MeshRelayService.processIncomingMessage(
      message,
    );

    return relayedMessage;
  }

  // Emergency type check
  static bool isEmergencySOS(
    RescueMessage message,
  ) {
    return message.type == 'sos' &&
        message.priority == 'critical';
  }

  // Supply type check
  static bool isSupplyRequest(
    RescueMessage message,
  ) {
    return message.type == 'supply';
  }

  // Standard chat
  static bool isChatMessage(
    RescueMessage message,
  ) {
    return message.type == 'chat';
  }
}