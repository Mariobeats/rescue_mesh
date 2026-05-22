import 'package:flutter/material.dart';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';
import '../models/message_model.dart';
import '../services/bluetooth_service.dart' as my_bluetooth;


List<String> globalMessages = [];

class MessageScreen extends StatefulWidget {
  const MessageScreen({super.key});

  @override
  State<MessageScreen> createState() => _MessageScreenState();
}

class _MessageScreenState extends State<MessageScreen> {
  TextEditingController controller = TextEditingController();
  BluetoothDevice? connectedDevice;

  @override
  void initState() {
    super.initState();
    _checkBluetoothAndListen();
  }

  void _checkBluetoothAndListen() async {
    // Assume device is already connected or handle connection
    // For simplicity, listen if device is set
    if (connectedDevice != null) {
      try {
        await my_bluetooth.MessagingService.listenForMessages(connectedDevice!, (message) {
          setState(() {
            globalMessages.add(message.content);
          });
        });
      } catch (e) {
        // Handle error
      }
    }
  }

  void _sendMessage() async {
    if (controller.text.isNotEmpty) {
      String msg = controller.text;
      setState(() {
        globalMessages.add(msg);
        controller.clear();
      });
      // Send via Bluetooth if connected
      if (connectedDevice != null) {
        Message message = Message(
          id: DateTime.now().toString(),
          sender: 'Me',
          content: msg,
          timestamp: DateTime.now(),
          isFromMe: true,
        );
        try {
          await my_bluetooth.MessagingService.sendMessage(connectedDevice!, message);
        } catch (e) {
          // Handle error, maybe show snackbar
        }
      }
    }
  }

  void _connectToDevice() async {
    try {
      List<ScanResult> results = await my_bluetooth.MessagingService.scanDevices();
      if (!mounted) return;

      if (results.isNotEmpty) {
        // Show dialog to select device
        showDialog(
          context: context,
          builder: (context) {
            return AlertDialog(
              title: const Text('Select Device'),
              content: SizedBox(
                width: double.maxFinite,
                child: ListView.builder(
                  itemCount: results.length,
                  itemBuilder: (context, index) {
                    final device = results[index].device;
                    return ListTile(
                      title: Text(device.platformName.isNotEmpty ? device.platformName : 'Unknown'),
                      onTap: () async {
                        Navigator.pop(context);
                        try {
                          await my_bluetooth.MessagingService.connect(device);
                          if (!context.mounted) return;

                          setState(() {
                            connectedDevice = device;
                          });
                          _checkBluetoothAndListen();
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Connected')),
                          );
                        } catch (e) {
                          if (!context.mounted) return;

                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text('Connection failed: $e')),
                          );
                        }
                      },
                    );
                  },
                ),
              ),
            );
          },
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('No devices found')),
        );
      }
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Scan failed: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Offline Messaging"),
        automaticallyImplyLeading: false,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            Navigator.pushReplacementNamed(context, '/home');
          },
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.bluetooth),
            onPressed: _connectToDevice,
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              itemCount: globalMessages.length,
              itemBuilder: (context, index) {
                return Container(
                  alignment: Alignment.centerRight,
                  margin: const EdgeInsets.symmetric(
                      vertical: 5, horizontal: 10),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.blue,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    globalMessages[index],
                    style: const TextStyle(color: Colors.white),
                  ),
                );
              },
            ),
          ),

          Row(
            children: [
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(8),
                  child: TextField(
                    controller: controller,
                    decoration: const InputDecoration(
                      hintText: "Type message...",
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
              ),
              IconButton(
                icon: const Icon(Icons.send),
                onPressed: _sendMessage,
              )
            ],
          )
        ],
      ),
    );
  }
}
