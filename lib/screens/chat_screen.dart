import 'package:flutter/material.dart';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';
import '../models/message_model.dart';
import '../services/bluetooth_service.dart' as my_bluetooth;

class ChatScreen extends StatefulWidget {
  final BluetoothDevice device;

  const ChatScreen({super.key, required this.device});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  List<Message> messages = [];
  final TextEditingController _controller = TextEditingController();

  @override
  void initState() {
    super.initState();
    _startListening();
  }

  void _startListening() async {
    try {
      await my_bluetooth.MessagingService.listenForMessages(widget.device, (message) {
        setState(() {
          messages.add(message);
        });
      });
    } catch (e) {
      // Handle error
    }
  }

  void _sendMessage() async {
    if (_controller.text.isNotEmpty) {
      Message message = Message(
        id: DateTime.now().toString(),
        sender: 'Me',
        content: _controller.text,
        timestamp: DateTime.now(),
        isFromMe: true,
      );
      setState(() {
        messages.add(message);
      });
      try {
        await my_bluetooth.MessagingService.sendMessage(widget.device, message);
      } catch (e) {
        // Handle error
      }
      _controller.clear();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Chat with ${widget.device.platformName}'),
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              itemCount: messages.length,
              itemBuilder: (context, index) {
                final message = messages[index];
                return ListTile(
                  title: Text(message.sender),
                  subtitle: Text(message.content),
                  trailing: Text(message.timestamp.toString()),
                );
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _controller,
                    decoration: const InputDecoration(hintText: 'Enter message'),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.send),
                  onPressed: _sendMessage,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
