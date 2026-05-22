import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/rescue_message.dart';

class MessageQueueService {
  static const String queueKey = 'rescue_message_queue';

  // Save new message
  static Future<void> saveMessage(RescueMessage message) async {
    final prefs = await SharedPreferences.getInstance();
    final queue = await getPendingMessages();

    queue.add(message);

    final encoded = queue.map((m) => jsonEncode(m.toJson())).toList();
    await prefs.setStringList(queueKey, encoded);
  }

  // Get all queued messages
  static Future<List<RescueMessage>> getPendingMessages() async {
    final prefs = await SharedPreferences.getInstance();
    final storedQueue = prefs.getStringList(queueKey) ?? [];

    return storedQueue
        .map((item) => RescueMessage.fromJson(jsonDecode(item)))
        .toList();
  }

  // Update message status
  static Future<void> updateMessageStatus(
    String messageId,
    String newStatus,
  ) async {
    final prefs = await SharedPreferences.getInstance();
    final queue = await getPendingMessages();

    final updatedQueue = queue.map((message) {
      if (message.messageId == messageId) {
        return message.copyWith(status: newStatus);
      }
      return message;
    }).toList();

    final encoded =
        updatedQueue.map((m) => jsonEncode(m.toJson())).toList();

    await prefs.setStringList(queueKey, encoded);
  }

  // Delete delivered/expired message
  static Future<void> deleteMessage(String messageId) async {
    final prefs = await SharedPreferences.getInstance();
    final queue = await getPendingMessages();

    final updatedQueue = queue
        .where((message) => message.messageId != messageId)
        .toList();

    final encoded =
        updatedQueue.map((m) => jsonEncode(m.toJson())).toList();

    await prefs.setStringList(queueKey, encoded);
  }

  // Clear full queue
  static Future<void> clearQueue() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(queueKey);
  }
}