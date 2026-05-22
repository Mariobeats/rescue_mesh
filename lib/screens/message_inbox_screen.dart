import 'package:flutter/material.dart';
import '../models/rescue_message.dart';
import '../services/message_queue_service.dart';

class MessageInboxScreen extends StatefulWidget {
  const MessageInboxScreen({super.key});

  @override
  State<MessageInboxScreen> createState() =>
      _MessageInboxScreenState();
}

class _MessageInboxScreenState
    extends State<MessageInboxScreen> {
  List<RescueMessage> messages = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    loadMessages();
  }

  Future<void> loadMessages() async {
    final loadedMessages =
        await MessageQueueService.getPendingMessages();

    setState(() {
      messages = loadedMessages.reversed.toList();
      isLoading = false;
    });
  }

  Color getPriorityColor(String priority) {
    switch (priority) {
      case 'critical':
        return Colors.red;
      case 'high':
        return Colors.orange;
      default:
        return Colors.blue;
    }
  }

  IconData getMessageIcon(String type) {
    switch (type) {
      case 'sos':
        return Icons.warning;
      case 'supply':
        return Icons.inventory;
      case 'chat':
        return Icons.chat;
      default:
        return Icons.message;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("RescueMesh Inbox"),
        backgroundColor: Colors.white,
      ),
      backgroundColor: const Color(0xffF2F4F7),
      body: isLoading
          ? const Center(
              child: CircularProgressIndicator(),
            )
          : messages.isEmpty
              ? const Center(
                  child: Text(
                    "No incoming messages",
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.all(12),
                  itemCount: messages.length,
                  itemBuilder: (context, index) {
                    final msg = messages[index];

                    return Card(
                      margin:
                          const EdgeInsets.only(bottom: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius:
                            BorderRadius.circular(14),
                      ),
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor:
                              getPriorityColor(
                            msg.priority,
                          ),
                          child: Icon(
                            getMessageIcon(msg.type),
                            color: Colors.white,
                          ),
                        ),
                        title: Text(
                          "${msg.senderName} • ${msg.type.toUpperCase()}",
                        ),
                        subtitle: Column(
                          crossAxisAlignment:
                              CrossAxisAlignment.start,
                          children: [
                            Text(
                              "Status: ${msg.status}",
                            ),
                            Text(
                              "Time: ${msg.timestamp}",
                              maxLines: 1,
                              overflow:
                                  TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                        trailing: Text(
                          msg.priority.toUpperCase(),
                          style: TextStyle(
                            color: getPriorityColor(
                              msg.priority,
                            ),
                            fontWeight:
                                FontWeight.bold,
                          ),
                        ),
                      ),
                    );
                  },
                ),
    );
  }
}