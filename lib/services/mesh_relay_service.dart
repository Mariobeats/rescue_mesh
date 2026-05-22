import '../models/rescue_message.dart';
import 'message_queue_service.dart';

class MeshRelayService {
  // Process incoming message
  static Future<RescueMessage?> processIncomingMessage(
    RescueMessage message,
  ) async {
    // Ignore expired messages
    if (message.hopCount >= message.maxHops) {
      return null;
    }

    // Save message locally
    await MessageQueueService.saveMessage(message);

    // Increment hop count
    final relayedMessage = message.copyWith(
      hopCount: message.hopCount + 1,
      status: 'relayed',
    );

    return relayedMessage;
  }
}